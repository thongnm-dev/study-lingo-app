// Package learning quản lý ngôn ngữ đang học và mục tiêu của từng ngôn ngữ.
package learning

import (
	"github.com/jackc/pgx/v5/pgxpool"
	"github.com/labstack/echo/v4"

	"github.com/thongnm-dev/study-lingo-app/backend/internal/modules/learning/service"
	"github.com/thongnm-dev/study-lingo-app/backend/internal/modules/learning/transport"
)

// Module là module learning đã nối các lớp.
type Module struct {
	handler  *transport.Handler
	signedIn []echo.MiddlewareFunc
}

// New nối các lớp của module. signedIn bảo vệ đường dẫn cần đăng nhập.
func New(pool *pgxpool.Pool, catalog service.Catalog, signedIn []echo.MiddlewareFunc) *Module {
	return &Module{handler: transport.New(service.New(pool, catalog)), signedIn: signedIn}
}

// Routes khai báo đường dẫn của module.
func (m *Module) Routes(e *echo.Echo) { m.handler.Routes(e, m.signedIn) }
