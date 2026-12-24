package transport

import (
	"net/http"
	"time"

	"github.com/google/uuid"
	"github.com/labstack/echo/v4"

	"github.com/thongnm-dev/study-lingo-app/backend/internal/modules/identity"
	"github.com/thongnm-dev/study-lingo-app/backend/internal/modules/learning/domain"
)

// ScriptCardsView là trạng thái ôn đọc và ôn viết của một chữ.
type ScriptCardsView struct {
	Read  *CardView `json:"read"`
	Write *CardView `json:"write"`
}

// NewScriptCardsView tạo ScriptCardsView.
func NewScriptCardsView(cards domain.ScriptCards) ScriptCardsView {
	view := func(c *domain.Card) *CardView {
		if c == nil {
			return nil
		}
		return &CardView{DueAt: c.DueAt, Strength: c.Strength()}
	}
	return ScriptCardsView{Read: view(cards.Read), Write: view(cards.Write)}
}

type handwritingRequest struct {
	ID                uuid.UUID `json:"id"`
	ItemID            uuid.UUID `json:"itemId"`
	Passed            bool      `json:"passed"`
	UsedHint          bool      `json:"usedHint"`
	Tries             int16     `json:"tries"`
	Issues            []string  `json:"issues"`
	EvaluatorVersion  string    `json:"evaluatorVersion"`
	StrokeDataVersion string    `json:"strokeDataVersion"`
	WrittenAt         time.Time `json:"writtenAt"`
}

func (h *Handler) handwriting(lang string) echo.HandlerFunc {
	return func(c echo.Context) error {
		var req handwritingRequest
		if err := c.Bind(&req); err != nil {
			return err
		}
		if req.ID == uuid.Nil || req.WrittenAt.IsZero() {
			return PublicError(domain.ErrBadHandwriting)
		}
		err := h.svc.SaveHandwriting(c.Request().Context(), identity.UserID(c), identity.Timezone(c), lang, domain.Handwriting(req))
		if err != nil {
			return PublicError(err)
		}
		return c.NoContent(http.StatusNoContent)
	}
}
