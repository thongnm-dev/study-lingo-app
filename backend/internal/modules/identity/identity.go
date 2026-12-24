// Package identity quản lý tài khoản và phiên đăng nhập.
package identity

import (
	"time"

	"github.com/google/uuid"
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

// SignedIn là lớp bảo vệ cho đường dẫn cần đăng nhập của module khác.
func (m *Module) SignedIn() []echo.MiddlewareFunc { return m.handler.SignedIn() }

// UserID trả người dùng của yêu cầu. Chỉ gọi trong đường dẫn có SignedIn.
func UserID(c echo.Context) uuid.UUID { return transport.Session(c).User.ID }

// Timezone trả múi giờ của người dùng, để tính ngày học. Tên lạ thì dùng giờ UTC.
func Timezone(c echo.Context) *time.Location {
	zone, err := time.LoadLocation(transport.Session(c).User.Timezone)
	if err != nil {
		return time.UTC
	}
	return zone
}
