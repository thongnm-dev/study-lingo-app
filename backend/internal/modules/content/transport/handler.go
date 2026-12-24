// Package transport nhận yêu cầu HTTP của module content.
package transport

import (
	"net/http"

	"github.com/labstack/echo/v4"

	"github.com/thongnm-dev/study-lingo-app/backend/internal/modules/content/service"
)

// Handler phục vụ các đường dẫn nội dung.
type Handler struct{ svc *service.Service }

// New tạo Handler.
func New(svc *service.Service) *Handler { return &Handler{svc: svc} }

type levelResponse struct {
	Code string `json:"code"`
	Open bool   `json:"open"`
}

type languageResponse struct {
	Lang   string          `json:"lang"`
	NameVi string          `json:"nameVi"`
	Levels []levelResponse `json:"levels"`
}

// Languages trả danh mục ngôn ngữ và cấp học.
func (h *Handler) Languages(c echo.Context) error {
	languages, err := h.svc.Languages(c.Request().Context())
	if err != nil {
		return err
	}
	items := make([]languageResponse, len(languages))
	for i, l := range languages {
		items[i] = languageResponse{Lang: l.Code, NameVi: l.NameVi, Levels: make([]levelResponse, len(l.Levels))}
		for j, level := range l.Levels {
			items[i].Levels[j] = levelResponse{Code: level.Code, Open: level.Open}
		}
	}
	return c.JSON(http.StatusOK, map[string]any{"items": items})
}
