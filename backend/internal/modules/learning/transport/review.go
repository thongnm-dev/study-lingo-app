package transport

import (
	"net/http"
	"time"

	"github.com/google/uuid"
	"github.com/labstack/echo/v4"

	"github.com/thongnm-dev/study-lingo-app/backend/internal/modules/identity"
	"github.com/thongnm-dev/study-lingo-app/backend/internal/modules/learning/domain"
)

// CardView là trạng thái ôn của một từ hoặc mẫu câu. Strength từ 0 (chưa ôn) tới 4.
type CardView struct {
	DueAt    time.Time `json:"dueAt"`
	Strength int       `json:"strength"`
}

// NewCardView trả nil nếu mục chưa vào lịch ôn.
func NewCardView(cards map[uuid.UUID]domain.Card, item uuid.UUID) *CardView {
	card, ok := cards[item]
	if !ok {
		return nil
	}
	return &CardView{DueAt: card.DueAt, Strength: card.Strength()}
}

// DueView là phần chung của một thẻ tới hạn. Days là số ngày hẹn lại nếu chọn Quên, Khó, Nhớ, Dễ.
type DueView struct {
	CardID uuid.UUID `json:"cardId"`
	Kind   string    `json:"kind"`
	Days   [4]int    `json:"days"`
}

// NewDueView tạo DueView.
func NewDueView(c domain.DueCard) DueView { return DueView{CardID: c.ID, Kind: c.Kind, Days: c.Days} }

type summaryResponse struct {
	Vocab   int        `json:"vocab"`
	Grammar int        `json:"grammar"`
	NextAt  *time.Time `json:"nextAt"`
}

func (h *Handler) reviewSummary(lang string) echo.HandlerFunc {
	return func(c echo.Context) error {
		plan, err := h.svc.Reviews(c.Request().Context(), identity.UserID(c), identity.Timezone(c), lang)
		if err != nil {
			return PublicError(err)
		}
		return c.JSON(http.StatusOK, summaryResponse{Vocab: plan.Count(domain.VocabCard), Grammar: plan.Count(domain.GrammarCard), NextAt: plan.NextAt})
	}
}

func (h *Handler) saveItem(lang string) echo.HandlerFunc {
	return func(c echo.Context) error {
		var req struct {
			ItemID uuid.UUID `json:"itemId"`
		}
		if err := c.Bind(&req); err != nil {
			return err
		}
		if err := h.svc.SaveItem(c.Request().Context(), identity.UserID(c), lang, req.ItemID); err != nil {
			return PublicError(err)
		}
		return c.NoContent(http.StatusNoContent)
	}
}

type reviewRequest struct {
	Reviews []struct {
		ID         uuid.UUID `json:"id"`
		CardID     uuid.UUID `json:"cardId"`
		Rating     int16     `json:"rating"`
		ReviewedAt time.Time `json:"reviewedAt"`
		UsedHint   bool      `json:"usedHint"`
	} `json:"reviews"`
}

func (h *Handler) review(lang string) echo.HandlerFunc {
	return func(c echo.Context) error {
		var req reviewRequest
		if err := c.Bind(&req); err != nil {
			return err
		}
		reviews := make([]domain.Review, len(req.Reviews))
		for i, r := range req.Reviews {
			if r.ID == uuid.Nil || r.ReviewedAt.IsZero() {
				return PublicError(domain.ErrBadReview)
			}
			reviews[i] = domain.Review(r)
		}
		if err := h.svc.Review(c.Request().Context(), identity.UserID(c), identity.Timezone(c), lang, reviews); err != nil {
			return PublicError(err)
		}
		return c.NoContent(http.StatusNoContent)
	}
}
