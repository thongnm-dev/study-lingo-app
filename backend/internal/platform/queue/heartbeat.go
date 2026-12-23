package queue

import (
	"context"
	"time"

	"github.com/riverqueue/river"
	"github.com/rs/zerolog"
)

type heartbeatArgs struct{}

// Kind là tên loại việc lưu trong hàng đợi.
func (heartbeatArgs) Kind() string { return "heartbeat" }

type heartbeatWorker struct {
	river.WorkerDefaults[heartbeatArgs]
	log zerolog.Logger
}

// Work ghi nhật ký để hệ thống theo dõi biết hàng đợi còn chạy.
func (w *heartbeatWorker) Work(context.Context, *river.Job[heartbeatArgs]) error {
	w.log.Info().Msg("queue heartbeat")
	return nil
}

func heartbeat() *river.PeriodicJob {
	return river.NewPeriodicJob(river.PeriodicInterval(5*time.Minute),
		func() (river.JobArgs, *river.InsertOpts) { return heartbeatArgs{}, nil },
		&river.PeriodicJobOpts{RunOnStart: true})
}
