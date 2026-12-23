// Package content quản lý danh mục ngôn ngữ, chuẩn và cấp học.
package content

import (
	"context"

	"github.com/jackc/pgx/v5/pgxpool"
	"github.com/labstack/echo/v4"

	"github.com/thongnm-dev/study-lingo-app/backend/internal/modules/content/domain"
	"github.com/thongnm-dev/study-lingo-app/backend/internal/modules/content/service"
	"github.com/thongnm-dev/study-lingo-app/backend/internal/modules/content/transport"
)

// Language là một ngôn ngữ học cùng các cấp.
type Language = domain.Language

// Module là module content đã nối các lớp.
type Module struct {
	svc      *service.Service
	signedIn []echo.MiddlewareFunc
}

// New nối các lớp của module. signedIn bảo vệ đường dẫn cần đăng nhập.
func New(pool *pgxpool.Pool, signedIn []echo.MiddlewareFunc) *Module {
	return &Module{svc: service.New(pool), signedIn: signedIn}
}

// Routes khai báo đường dẫn của module.
func (m *Module) Routes(e *echo.Echo) {
	e.GET("/v1/languages", transport.New(m.svc).Languages, m.signedIn...)
}

// Languages trả mọi ngôn ngữ đang mở cùng các cấp.
func (m *Module) Languages(ctx context.Context) ([]Language, error) { return m.svc.Languages(ctx) }
