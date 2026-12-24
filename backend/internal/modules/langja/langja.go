// Package langja là trung tâm tiếng Nhật: chặng, bài theo tuyến, Kana, Kanji, từ vựng và ngữ pháp.
package langja

import (
	"github.com/jackc/pgx/v5/pgxpool"
	"github.com/labstack/echo/v4"

	"github.com/thongnm-dev/study-lingo-app/backend/internal/modules/langja/service"
	"github.com/thongnm-dev/study-lingo-app/backend/internal/modules/langja/transport"
)

// Module là module tiếng Nhật đã nối các lớp.
type Module struct {
	*service.Service
	signedIn []echo.MiddlewareFunc
}

// New nối các lớp của module. signedIn bảo vệ đường dẫn cần đăng nhập.
func New(pool *pgxpool.Pool, catalog service.Catalog, study service.Study, signedIn []echo.MiddlewareFunc) *Module {
	return &Module{Service: service.New(pool, catalog, study), signedIn: signedIn}
}

// Routes khai báo đường dẫn của module.
func (m *Module) Routes(e *echo.Echo) {
	h := transport.New(m.Service)
	g := e.Group("/v1/ja", m.signedIn...)
	g.GET("/roadmap", h.Roadmap)
	g.GET("/vocabulary", h.Vocabulary)
	g.GET("/vocabulary/:id", h.Word)
	g.GET("/grammar", h.Grammar)
	g.GET("/grammar/:id", h.GrammarPoint)
	g.GET("/reviews/due", h.Due)
	g.GET("/units/:id", h.Lesson)
}
