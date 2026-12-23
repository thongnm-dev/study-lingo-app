// Package database chứa các tệp di chuyển và cách áp dụng chúng.
package database

import (
	"embed"
	"errors"
	"fmt"
	"strings"

	"github.com/golang-migrate/migrate/v4"
	_ "github.com/golang-migrate/migrate/v4/database/pgx/v5" // đăng ký trình điều khiển pgx5
	"github.com/golang-migrate/migrate/v4/source/iofs"
)

//go:embed migrations/*.sql
var files embed.FS

// Migrate áp dụng các tệp di chuyển còn thiếu. Có khóa ở cơ sở dữ liệu nên chạy chồng nhau vẫn an toàn.
func Migrate(databaseURL string) (err error) {
	src, err := iofs.New(files, "migrations")
	if err != nil {
		return fmt.Errorf("read migrations: %w", err)
	}
	_, rest, ok := strings.Cut(databaseURL, "://")
	if !ok {
		return errors.New("database url has no scheme")
	}
	m, err := migrate.NewWithSourceInstance("iofs", src, "pgx5://"+rest)
	if err != nil {
		return fmt.Errorf("open migrator: %w", err)
	}
	defer func() {
		srcErr, dbErr := m.Close()
		err = errors.Join(err, srcErr, dbErr)
	}()
	if err := m.Up(); err != nil && !errors.Is(err, migrate.ErrNoChange) {
		return fmt.Errorf("apply migrations: %w", err)
	}
	return nil
}
