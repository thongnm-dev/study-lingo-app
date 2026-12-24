package transport

import (
	"net/http"
	"strings"

	"github.com/google/uuid"
	"github.com/labstack/echo/v4"

	"github.com/thongnm-dev/study-lingo-app/backend/internal/modules/identity"
	"github.com/thongnm-dev/study-lingo-app/backend/internal/modules/langzh/service"
	"github.com/thongnm-dev/study-lingo-app/backend/internal/modules/learning"
)

// itemView là phần chung của một từ hoặc mẫu câu khi tra cứu. Lesson là bài dạy mục này.
type itemView struct {
	Card   *learning.CardView `json:"card"`
	Lesson nextView           `json:"lesson"`
	Search string             `json:"search"`
}

type wordView struct {
	service.Vocab
	itemView
}

type grammarView struct {
	service.Grammar
	itemView
}

// refs trả các bài trên lộ trình theo mã bài.
func refs(lib service.Library) map[uuid.UUID]nextView {
	_, views := newRoadmap(lib.Path, lib.Units)
	return views
}

func newWordView(lib service.Library, lessons map[uuid.UUID]nextView, v service.Vocab) wordView {
	return wordView{Vocab: v, itemView: itemView{
		Card: learning.NewCardView(lib.Cards, v.ID), Lesson: lessons[lib.Lessons[v.ID]],
		Search: learning.SearchKey(v.Simplified, v.Pinyin, strings.ReplaceAll(v.Pinyin, " ", ""), v.HanViet, v.Vi),
	}}
}

func newGrammarView(lib service.Library, lessons map[uuid.UUID]nextView, g service.Grammar) grammarView {
	return grammarView{Grammar: g, itemView: itemView{
		Card: learning.NewCardView(lib.Cards, g.ID), Lesson: lessons[lib.Lessons[g.ID]],
		Search: learning.SearchKey(g.Pattern, g.ContrastVi, g.ExplanationVi),
	}}
}

// Vocabulary trả từ vựng của cấp đang học, theo thứ tự lộ trình.
func (h *Handler) Vocabulary(c echo.Context) error {
	lib, err := h.svc.Vocabulary(c.Request().Context(), identity.UserID(c))
	if err != nil {
		return learning.PublicError(err)
	}
	lessons, items := refs(lib), make([]wordView, len(lib.Vocab))
	for i, v := range lib.Vocab {
		items[i] = newWordView(lib, lessons, v)
	}
	return c.JSON(http.StatusOK, map[string]any{"level": lib.Path.Level, "items": items})
}

type wordResponse struct {
	wordView
	Characters []service.Hanzi `json:"characters"`
	Related    []service.Vocab `json:"related"`
}

// Word trả một từ.
func (h *Handler) Word(c echo.Context) error {
	id, err := learning.UnitID(c)
	if err != nil {
		return err
	}
	lib, err := h.svc.Word(c.Request().Context(), identity.UserID(c), id)
	if err != nil {
		return learning.PublicError(err)
	}
	return c.JSON(http.StatusOK, wordResponse{
		wordView: newWordView(lib, refs(lib), lib.Vocab[0]), Characters: lib.Hanzi, Related: lib.Vocab[1:],
	})
}

// Grammar trả các mẫu câu của cấp đang học, theo thứ tự lộ trình.
func (h *Handler) Grammar(c echo.Context) error {
	lib, err := h.svc.GrammarPoints(c.Request().Context(), identity.UserID(c))
	if err != nil {
		return learning.PublicError(err)
	}
	lessons, items := refs(lib), make([]grammarView, len(lib.Grammar))
	for i, g := range lib.Grammar {
		items[i] = newGrammarView(lib, lessons, g)
	}
	return c.JSON(http.StatusOK, map[string]any{"level": lib.Path.Level, "items": items})
}

type grammarPointResponse struct {
	grammarView
	Questions []learning.QuestionView `json:"questions"`
}

// GrammarPoint trả một mẫu câu kèm câu hỏi luyện tập.
func (h *Handler) GrammarPoint(c echo.Context) error {
	id, err := learning.UnitID(c)
	if err != nil {
		return err
	}
	lib, questions, err := h.svc.GrammarPoint(c.Request().Context(), identity.UserID(c), id)
	if err != nil {
		return learning.PublicError(err)
	}
	return c.JSON(http.StatusOK, grammarPointResponse{
		grammarView: newGrammarView(lib, refs(lib), lib.Grammar[0]), Questions: learning.NewQuestionViews(questions),
	})
}

type dueView struct {
	learning.DueView
	Vocab   *service.Vocab   `json:"vocab"`
	Grammar *service.Grammar `json:"grammar"`
}

// Due trả các thẻ của phiên ôn kế tiếp. total là số thẻ còn lại của hôm nay.
func (h *Handler) Due(c echo.Context) error {
	plan, content, err := h.svc.Due(c.Request().Context(), identity.UserID(c), identity.Timezone(c))
	if err != nil {
		return learning.PublicError(err)
	}
	words, points := map[uuid.UUID]*service.Vocab{}, map[uuid.UUID]*service.Grammar{}
	for i, v := range content.Vocab {
		words[v.ID] = &content.Vocab[i]
	}
	for i, g := range content.Grammar {
		points[g.ID] = &content.Grammar[i]
	}
	cards := []dueView{}
	for _, card := range plan.Session() {
		cards = append(cards, dueView{DueView: learning.NewDueView(card), Vocab: words[card.ItemID], Grammar: points[card.ItemID]})
	}
	return c.JSON(http.StatusOK, map[string]any{"total": len(plan.Due), "nextAt": plan.NextAt, "cards": cards})
}
