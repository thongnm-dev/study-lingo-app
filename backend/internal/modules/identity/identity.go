// Package identity quản lý tài khoản và phiên đăng nhập.
package identity

import (
	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgxpool"
	"github.com/labstack/echo/v4"
	"github.com/riverqueue/river"

	"github.com/thongnm-dev/study-lingo-app/backend/internal/modules/identity/service"
	"github.com/thongnm-dev/study-lingo-app/backend/internal/modules/identity/transport"
)

// Module là module identity đã nối các lớp.
type Module struct{ handler *transport.Handler }

// New nối các lớp của module.
func New(pool *pgxpool.Pool, jobs *river.Client[pgx.Tx], secureCookie bool) (*Module, error) {
	svc, err := service.New(pool, jobs)
	if err != nil {
		return nil, err
	}
	return &Module{handler: transport.New(svc, secureCookie)}, nil
}

// Routes khai báo đường dẫn của module.
func (m *Module) Routes(e *echo.Echo) { m.handler.Routes(e) }
