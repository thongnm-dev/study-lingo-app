// Package transport nhận yêu cầu HTTP của module learning.
package transport

import (
	"context"
	"encoding/json"
	"net/http"
	"slices"
	"time"

	"github.com/google/uuid"
	"github.com/labstack/echo/v4"

	"github.com/thongnm-dev/study-lingo-app/backend/internal/modules/identity"
	"github.com/thongnm-dev/study-lingo-app/backend/internal/modules/learning/domain"
	"github.com/thongnm-dev/study-lingo-app/backend/internal/platform/apierror"
)

const minMinutes, maxMinutes = 5, 240

var reasons = []string{"travel", "work", "exam", "hobby"}

// Service là phần nghiệp vụ mà Handler cần.
type Service interface {
	Enrollments(ctx context.Context, userID uuid.UUID) ([]domain.Enrollment, error)
	Save(ctx context.Context, userID uuid.UUID, lang string, change domain.Change) (domain.Enrollment, error)
	Open(ctx context.Context, userID uuid.UUID, lang string) error
	SavePosition(ctx context.Context, userID uuid.UUID, lang string, unitID uuid.UUID, position json.RawMessage, savedAt time.Time) error
	Submit(ctx context.Context, userID uuid.UUID, zone *time.Location, lang string, attempt domain.Attempt) (domain.Result, error)
	Reviews(ctx context.Context, userID uuid.UUID, zone *time.Location, lang string) (domain.ReviewPlan, error)
	SaveItem(ctx context.Context, userID uuid.UUID, lang string, item uuid.UUID) error
	SaveHandwriting(ctx context.Context, userID uuid.UUID, zone *time.Location, lang string, h domain.Handwriting) error
	Review(ctx context.Context, userID uuid.UUID, zone *time.Location, lang string, reviews []domain.Review) error
}

// Handler phục vụ các đường dẫn học tập.
type Handler struct{ svc Service }

// New tạo Handler.
func New(svc Service) *Handler { return &Handler{svc: svc} }

// Routes khai báo đường dẫn. signedIn là lớp bảo vệ của module identity.
func (h *Handler) Routes(e *echo.Echo, signedIn []echo.MiddlewareFunc) {
	g := e.Group("/v1/enrollments", signedIn...)
	g.GET("", h.list)
	g.PUT("/:lang", h.save)
	g.POST("/:lang/open", h.open)
	// Lưu chỗ học, nộp bài và ghi kết quả ôn giống nhau ở ba ngôn ngữ. Nội dung bài do module của từng ngôn ngữ trả.
	for _, lang := range []string{"en", "ja", "zh"} {
		study := e.Group("/v1/"+lang, signedIn...)
		study.PUT("/units/:id/position", h.savePosition(lang))
		study.POST("/attempts", h.submit(lang))
		study.POST("/saved-items", h.saveItem(lang))
		study.GET("/reviews/summary", h.reviewSummary(lang))
		study.POST("/reviews", h.review(lang))
	}
	e.POST("/v1/ja/handwriting", h.handwriting("ja"), signedIn...)
}

type enrollmentResponse struct {
	Lang         string     `json:"lang"`
	Level        string     `json:"level"`
	Reason       string     `json:"reason,omitempty"`
	DailyMinutes int16      `json:"dailyMinutes"`
	KnowsKana    bool       `json:"knowsKana"`
	Hidden       bool       `json:"hidden"`
	LastOpenedAt *time.Time `json:"lastOpenedAt"`
}

func (h *Handler) list(c echo.Context) error {
	enrollments, err := h.svc.Enrollments(c.Request().Context(), identity.UserID(c))
	if err != nil {
		return err
	}
	items := make([]enrollmentResponse, len(enrollments))
	for i, e := range enrollments {
		items[i] = enrollmentResponse(e)
	}
	return c.JSON(http.StatusOK, map[string]any{"items": items})
}

type saveRequest struct {
	Level        *string `json:"level"`
	Reason       *string `json:"reason"`
	DailyMinutes *int16  `json:"dailyMinutes"`
	KnowsKana    *bool   `json:"knowsKana"`
	Hidden       *bool   `json:"hidden"`
}

func (h *Handler) save(c echo.Context) error {
	lang := c.Param("lang")
	var req saveRequest
	if err := c.Bind(&req); err != nil {
		return err
	}
	fields := map[string]any{}
	if req.Reason != nil && !slices.Contains(reasons, *req.Reason) {
		fields["reason"] = "Lý do không hợp lệ."
	}
	if m := req.DailyMinutes; m != nil && (*m < minMinutes || *m > maxMinutes) {
		fields["dailyMinutes"] = "Chọn từ 5 đến 240 phút mỗi ngày."
	}
	if req.KnowsKana != nil && lang != "ja" {
		fields["knowsKana"] = "Chỉ tiếng Nhật có chặng Kana."
	}
	if len(fields) > 0 {
		return invalid(fields)
	}
	enrollment, err := h.svc.Save(c.Request().Context(), identity.UserID(c), lang, domain.Change(req))
	if err != nil {
		return PublicError(err)
	}
	return c.JSON(http.StatusOK, enrollmentResponse(enrollment))
}

func (h *Handler) open(c echo.Context) error {
	if err := h.svc.Open(c.Request().Context(), identity.UserID(c), c.Param("lang")); err != nil {
		return PublicError(err)
	}
	return c.NoContent(http.StatusNoContent)
}

func invalid(fields map[string]any) error {
	return &apierror.Error{
		Status: http.StatusBadRequest, Code: "VALIDATION_FAILED",
		Message: "Thông tin chưa hợp lệ. Bạn kiểm tra lại nhé.", Details: map[string]any{"fields": fields},
	}
}
