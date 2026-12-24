// Package transport nhận yêu cầu HTTP của module content.
package transport

import (
	"net/http"
	"path/filepath"
	"regexp"

	"github.com/labstack/echo/v4"

	"github.com/thongnm-dev/study-lingo-app/backend/internal/modules/content/service"
)

// Handler phục vụ các đường dẫn nội dung.
type Handler struct {
	svc      *service.Service
	mediaDir string
}

// New tạo Handler. mediaDir là thư mục chứa bản thu.
func New(svc *service.Service, mediaDir string) *Handler {
	return &Handler{svc: svc, mediaDir: mediaDir}
}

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

var mediaKey = regexp.MustCompile(`^[0-9a-f]{32}\.(mp3|m4a|wav)$`)

// Media trả một bản thu. Khóa được tính từ nội dung tệp nên trình duyệt có thể giữ mãi.
func (h *Handler) Media(c echo.Context) error {
	key := c.Param("key")
	if !mediaKey.MatchString(key) {
		return echo.ErrNotFound
	}
	header := c.Response().Header()
	header.Set(echo.HeaderCacheControl, "public, max-age=31536000, immutable")
	header.Set(echo.HeaderXContentTypeOptions, "nosniff")
	header.Set(echo.HeaderContentType, MediaTypes[filepath.Ext(key)])
	if err := c.File(filepath.Join(h.mediaDir, key)); err != nil {
		header.Del(echo.HeaderCacheControl)
		return err
	}
	return nil
}

// MediaTypes là các định dạng âm thanh được nhận.
var MediaTypes = map[string]string{".mp3": "audio/mpeg", ".m4a": "audio/mp4", ".wav": "audio/wav"}
