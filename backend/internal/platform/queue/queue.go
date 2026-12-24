// Package queue chạy việc nền bằng River, lưu trong PostgreSQL.
package queue

import (
	"context"
	"fmt"

	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgxpool"
	"github.com/riverqueue/river"
	"github.com/riverqueue/river/riverdriver/riverpgxv5"
	"github.com/riverqueue/river/rivermigrate"
	"github.com/rs/zerolog"
)

const schema = "queue"

// Migrate tạo hoặc nâng cấp các bảng của River.
func Migrate(ctx context.Context, pool *pgxpool.Pool) error {
	m, err := rivermigrate.New(riverpgxv5.New(pool), &rivermigrate.Config{Schema: schema})
	if err != nil {
		return fmt.Errorf("open queue migrator: %w", err)
	}
	if _, err := m.Migrate(ctx, rivermigrate.DirectionUp, nil); err != nil {
		return fmt.Errorf("migrate queue: %w", err)
	}
	return nil
}

// New tạo client xử lý việc nền với các worker đã đăng ký.
func New(pool *pgxpool.Pool, workers *river.Workers, log zerolog.Logger) (*river.Client[pgx.Tx], error) {
	river.AddWorker(workers, &heartbeatWorker{log: log})
	client, err := river.NewClient(riverpgxv5.New(pool), &river.Config{
		Schema:       schema,
		Queues:       map[string]river.QueueConfig{river.QueueDefault: {MaxWorkers: 20}},
		Workers:      workers,
		PeriodicJobs: []*river.PeriodicJob{heartbeat()},
	})
	if err != nil {
		return nil, fmt.Errorf("create queue client: %w", err)
	}
	return client, nil
}

// NewInserter tạo client chỉ thêm việc vào hàng đợi, dùng cho API.
func NewInserter(pool *pgxpool.Pool) (*river.Client[pgx.Tx], error) {
	client, err := river.NewClient(riverpgxv5.New(pool), &river.Config{Schema: schema})
	if err != nil {
		return nil, fmt.Errorf("create queue inserter: %w", err)
	}
	return client, nil
}
