// Package dbtest tạo cơ sở dữ liệu riêng cho từng kiểm thử.
package dbtest

import (
	"context"
	"crypto/rand"
	"net/url"
	"os"
	"strings"
	"testing"

	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgxpool"

	"github.com/thongnm-dev/study-lingo-app/backend/internal/platform/database"
	"github.com/thongnm-dev/study-lingo-app/backend/internal/platform/queue"
)

// New trả cơ sở dữ liệu mới đã áp dụng mọi tệp di chuyển. Bỏ qua kiểm thử nếu thiếu TEST_DATABASE_URL.
func New(t *testing.T) *pgxpool.Pool {
	t.Helper()
	base := os.Getenv("TEST_DATABASE_URL")
	if base == "" {
		t.Skip("TEST_DATABASE_URL is not set")
	}
	ctx := context.Background()
	admin, err := pgx.Connect(ctx, base)
	if err != nil {
		t.Fatal(err)
	}
	t.Cleanup(func() { _ = admin.Close(ctx) }) // kiểm thử đã xong, lỗi đóng kết nối không còn ý nghĩa
	name := "test_" + strings.ToLower(rand.Text())
	if _, err := admin.Exec(ctx, "CREATE DATABASE "+name); err != nil {
		t.Fatal(err)
	}
	t.Cleanup(func() {
		if _, err := admin.Exec(ctx, "DROP DATABASE "+name+" WITH (FORCE)"); err != nil {
			t.Errorf("drop test database: %v", err)
		}
	})
	target, err := url.Parse(base)
	if err != nil {
		t.Fatal(err)
	}
	target.Path = "/" + name
	if err := database.Migrate(target.String()); err != nil {
		t.Fatal(err)
	}
	pool, err := pgxpool.New(ctx, target.String())
	if err != nil {
		t.Fatal(err)
	}
	t.Cleanup(pool.Close)
	if err := queue.Migrate(ctx, pool); err != nil {
		t.Fatal(err)
	}
	return pool
}
