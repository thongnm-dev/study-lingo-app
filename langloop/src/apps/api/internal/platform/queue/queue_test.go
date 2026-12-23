package queue_test

import (
	"context"
	"os"
	"sync"
	"testing"
	"time"

	"github.com/jackc/pgx/v5/pgxpool"
	"github.com/riverqueue/river"
	"github.com/rs/zerolog"

	"github.com/thongnm-dev/study-lingo-app/langloop/src/apps/api/internal/platform/database"
	"github.com/thongnm-dev/study-lingo-app/langloop/src/apps/api/internal/platform/queue"
)

type pingArgs struct{}

func (pingArgs) Kind() string { return "test_ping" }

type pingWorker struct {
	river.WorkerDefaults[pingArgs]
	done chan struct{}
}

func (w *pingWorker) Work(context.Context, *river.Job[pingArgs]) error {
	close(w.done)
	return nil
}

// Một giao dịch bị hủy thì việc nền không được chạy. Giao dịch thành công thì việc chạy đúng một lần.
// Đây là điều luồng "hoàn thành bài học" dựa vào.
func TestQueue_InsertFollowsTransaction(t *testing.T) {
	url := os.Getenv("TEST_DATABASE_URL")
	if url == "" {
		t.Skip("TEST_DATABASE_URL is not set")
	}
	ctx, cancel := context.WithTimeout(context.Background(), 30*time.Second)
	defer cancel()

	var wg sync.WaitGroup
	for range 3 {
		wg.Go(func() {
			if err := database.Migrate(url); err != nil {
				t.Errorf("concurrent migrate: %v", err)
			}
		})
	}
	wg.Wait()

	pool, err := pgxpool.New(ctx, url)
	if err != nil {
		t.Fatal(err)
	}
	defer pool.Close()
	if err := queue.Migrate(ctx, pool); err != nil {
		t.Fatal(err)
	}

	workers := river.NewWorkers()
	w := &pingWorker{done: make(chan struct{})}
	river.AddWorker(workers, w)
	client, err := queue.New(pool, workers, zerolog.Nop())
	if err != nil {
		t.Fatal(err)
	}
	insert := func(commit bool) int64 {
		tx, err := pool.Begin(ctx)
		if err != nil {
			t.Fatal(err)
		}
		defer func() { _ = tx.Rollback(ctx) }() // không còn tác dụng sau khi commit
		res, err := client.InsertTx(ctx, tx, pingArgs{}, nil)
		if err != nil {
			t.Fatal(err)
		}
		if commit {
			if err := tx.Commit(ctx); err != nil {
				t.Fatal(err)
			}
		}
		return res.Job.ID
	}
	cancelled, kept := insert(false), insert(true)

	var found []int64
	rows, err := pool.Query(ctx, "SELECT id FROM queue.river_job WHERE id = ANY($1)", []int64{cancelled, kept})
	if err != nil {
		t.Fatal(err)
	}
	for rows.Next() {
		var id int64
		if err := rows.Scan(&id); err != nil {
			t.Fatal(err)
		}
		found = append(found, id)
	}
	if rows.Err() != nil || len(found) != 1 || found[0] != kept {
		t.Fatalf("jobs = %v, want only %d (err %v)", found, kept, rows.Err())
	}

	if err := client.Start(ctx); err != nil {
		t.Fatal(err)
	}
	select {
	case <-w.done:
	case <-ctx.Done():
		t.Fatal("job did not run")
	}
	if err := client.Stop(ctx); err != nil {
		t.Fatal(err)
	}
}
