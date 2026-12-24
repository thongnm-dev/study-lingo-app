// Lệnh langloop chạy backend: api, worker, migrate, và import để nhập tệp bài học.
//
//	go run ./cmd/langloop import đường-dẫn [đường-dẫn ...]
package main

import (
	"context"
	"errors"
	"fmt"
	"net/http"
	"os"
	"os/signal"
	"syscall"
	"time"
	_ "time/tzdata" // máy chủ có thể không cài sẵn dữ liệu múi giờ

	"github.com/jackc/pgx/v5/pgxpool"
	"github.com/riverqueue/river"
	"github.com/rs/zerolog"

	"github.com/thongnm-dev/study-lingo-app/backend/internal/config"
	"github.com/thongnm-dev/study-lingo-app/backend/internal/lessonimport"
	"github.com/thongnm-dev/study-lingo-app/backend/internal/modules/content"
	"github.com/thongnm-dev/study-lingo-app/backend/internal/modules/identity"
	"github.com/thongnm-dev/study-lingo-app/backend/internal/modules/langen"
	"github.com/thongnm-dev/study-lingo-app/backend/internal/modules/langja"
	"github.com/thongnm-dev/study-lingo-app/backend/internal/modules/langzh"
	"github.com/thongnm-dev/study-lingo-app/backend/internal/modules/learning"
	"github.com/thongnm-dev/study-lingo-app/backend/internal/platform/database"
	"github.com/thongnm-dev/study-lingo-app/backend/internal/platform/mail"
	"github.com/thongnm-dev/study-lingo-app/backend/internal/platform/queue"
	"github.com/thongnm-dev/study-lingo-app/backend/internal/server"
)

const shutdownTimeout = 15 * time.Second

func main() {
	log := zerolog.New(os.Stdout).With().Timestamp().Logger()
	ctx, stop := signal.NotifyContext(context.Background(), os.Interrupt, syscall.SIGTERM)
	defer stop()
	if err := run(ctx, os.Args[1:], log); err != nil {
		log.Error().Err(err).Msg("langloop stopped")
		stop()
		os.Exit(1)
	}
}

func run(ctx context.Context, args []string, log zerolog.Logger) error {
	if len(args) == 0 || (args[0] == "import") != (len(args) > 1) {
		return errors.New("usage: langloop api|worker|migrate, or langloop import <paths>")
	}
	cfg, err := config.Load(os.Getenv)
	if err != nil {
		return fmt.Errorf("load config: %w", err)
	}
	pool, err := pgxpool.New(ctx, cfg.DatabaseURL)
	if err != nil {
		return fmt.Errorf("create pool: %w", err)
	}
	defer pool.Close()

	switch args[0] {
	case "api":
		return runAPI(ctx, cfg, pool, log)
	case "worker":
		return runWorker(ctx, cfg, pool, log)
	case "migrate":
		if err := database.Migrate(cfg.DatabaseURL); err != nil {
			return err
		}
		return queue.Migrate(ctx, pool)
	case "import":
		importer := lessonimport.Importer{
			Pool: pool, Catalog: content.New(pool, content.Options{}, nil), MediaDir: cfg.MediaDir, Report: func(line string) { fmt.Println(line) },
		}
		return importer.Run(ctx, args[1:])
	default:
		return fmt.Errorf("unknown mode %q", args[0])
	}
}

func runAPI(ctx context.Context, cfg config.Config, pool *pgxpool.Pool, log zerolog.Logger) error {
	jobs, err := queue.NewInserter(pool)
	if err != nil {
		return err
	}
	accounts, err := identity.New(pool, jobs, cfg.Env != "local")
	if err != nil {
		return err
	}
	catalog := content.New(pool, content.Options{ShowDrafts: cfg.ShowDrafts, MediaDir: cfg.MediaDir}, accounts.SignedIn())
	study := learning.New(pool, catalog, accounts.SignedIn())
	english := langen.New(pool, catalog, study, accounts.SignedIn())
	japanese, err := langja.New(pool, catalog, study, accounts.SignedIn())
	if err != nil {
		return err
	}
	chinese := langzh.New(pool, catalog, study, accounts.SignedIn())
	e := server.New(pool, log, accounts.Routes, catalog.Routes, study.Routes, english.Routes, japanese.Routes, chinese.Routes)
	failed := make(chan error, 1)
	go func() { failed <- e.Start(fmt.Sprintf(":%d", cfg.Port)) }()
	log.Info().Int("port", cfg.Port).Str("env", cfg.Env).Msg("api started")
	select {
	case err := <-failed:
		if errors.Is(err, http.ErrServerClosed) {
			return nil
		}
		return fmt.Errorf("serve: %w", err)
	case <-ctx.Done():
	}
	stopCtx, cancel := context.WithTimeout(context.WithoutCancel(ctx), shutdownTimeout)
	defer cancel()
	return e.Shutdown(stopCtx)
}

func runWorker(ctx context.Context, cfg config.Config, pool *pgxpool.Pool, log zerolog.Logger) error {
	// Việc nền của từng module đăng ký ở đây.
	workers := river.NewWorkers()
	mailer, err := mail.NewWorker(cfg.Mail)
	if err != nil {
		return err
	}
	river.AddWorker(workers, mailer)
	client, err := queue.New(pool, workers, log)
	if err != nil {
		return err
	}
	if err := client.Start(context.WithoutCancel(ctx)); err != nil {
		return fmt.Errorf("start worker: %w", err)
	}
	log.Info().Msg("worker started")
	<-ctx.Done()
	stopCtx, cancel := context.WithTimeout(context.WithoutCancel(ctx), shutdownTimeout)
	defer cancel()
	return client.Stop(stopCtx)
}
