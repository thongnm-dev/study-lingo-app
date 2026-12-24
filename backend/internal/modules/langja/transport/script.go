package transport

import (
	"net/http"
	"strings"
	"time"

	"github.com/google/uuid"
	"github.com/labstack/echo/v4"

	"github.com/thongnm-dev/study-lingo-app/backend/internal/modules/identity"
	"github.com/thongnm-dev/study-lingo-app/backend/internal/modules/langja/service"
	"github.com/thongnm-dev/study-lingo-app/backend/internal/modules/learning"
)

// exampleView là một từ ví dụ của một chữ.
type exampleView struct {
	ID      uuid.UUID `json:"id"`
	Written string    `json:"written"`
	Kana    string    `json:"kana"`
	Vi      string    `json:"vi"`
	Audio   string    `json:"audio"`
}

// characterView là phần chung của một chữ Kana hoặc Kanji khi tra cứu.
type characterView struct {
	Cards learning.ScriptCardsView `json:"cards"`
	Words []exampleView            `json:"words"`
}

func newCharacterView(c service.Character) characterView {
	view := characterView{Cards: learning.NewScriptCardsView(c.Cards), Words: make([]exampleView, len(c.Words))}
	for i, w := range c.Words {
		view.Words[i] = exampleView{ID: w.ID, Written: w.Written, Kana: w.Kana, Vi: w.Vi, Audio: w.Audio}
	}
	return view
}

type kanaView struct {
	service.Kana
	characterView
}

// Kana trả bảng Hiragana và Katakana.
func (h *Handler) Kana(c echo.Context) error {
	chart, err := h.svc.KanaChart(c.Request().Context(), identity.UserID(c))
	if err != nil {
		return learning.PublicError(err)
	}
	items := make([]kanaView, len(chart.Kana))
	for i, k := range chart.Kana {
		items[i] = kanaView{Kana: k, characterView: newCharacterView(chart.Details[k.ID])}
	}
	return c.JSON(http.StatusOK, map[string]any{"items": items})
}

type kanjiView struct {
	service.Kanji
	characterView
	Lesson nextView `json:"lesson"`
	Search string   `json:"search"`
}

// Kanji trả Kanji của cấp đang học, theo thứ tự lộ trình.
func (h *Handler) Kanji(c echo.Context) error {
	list, err := h.svc.KanjiList(c.Request().Context(), identity.UserID(c))
	if err != nil {
		return learning.PublicError(err)
	}
	lessons, items := refs(list.Library), make([]kanjiView, len(list.Kanji))
	for i, k := range list.Kanji {
		readings := strings.Join(append(append([]string{}, k.On...), k.Kun...), " ")
		items[i] = kanjiView{
			Kanji: k, characterView: newCharacterView(list.Details[k.ID]), Lesson: lessons[list.Lessons[k.ID]],
			Search: learning.SearchKey(k.Symbol, readings, service.Romaji(readings), k.HanViet, k.Vi, k.Radical),
		}
	}
	return c.JSON(http.StatusOK, map[string]any{"level": list.Path.Level, "items": items})
}

// maxSymbols giới hạn số chữ trong một lần xin dữ liệu nét.
const maxSymbols = 200

// Strokes trả dữ liệu nét của các chữ trong tham số symbols. Chữ chưa có dữ liệu thì không có trong kết quả.
func (h *Handler) Strokes(c echo.Context) error {
	symbols := strings.Split(c.QueryParam("symbols"), "")
	return c.JSON(http.StatusOK, h.svc.Strokes(symbols[:min(len(symbols), maxSymbols)]))
}

type scriptCardView struct {
	learning.DueView
	Kana    *service.Kana    `json:"kana"`
	Kanji   *service.Kanji   `json:"kanji"`
	Reading *service.Reading `json:"reading"`
}

type scriptDueResponse struct {
	Total  int              `json:"total"`
	Counts map[string]int   `json:"counts"`
	NextAt *time.Time       `json:"nextAt"`
	Cards  []scriptCardView `json:"cards"`
}

// ScriptDue trả lịch ôn chữ hôm nay và các thẻ của phiên đầu tiên.
func (h *Handler) ScriptDue(c echo.Context) error {
	due, err := h.svc.ScriptDue(c.Request().Context(), identity.UserID(c), identity.Timezone(c))
	if err != nil {
		return learning.PublicError(err)
	}
	cards := make([]scriptCardView, len(due.Cards))
	for i, card := range due.Cards {
		cards[i] = scriptCardView{DueView: card.Due, Kana: card.Kana, Kanji: card.Kanji, Reading: card.Reading}
	}
	return c.JSON(http.StatusOK, scriptDueResponse{Total: len(due.Plan.Due), Counts: due.Counts, NextAt: due.Plan.NextAt, Cards: cards})
}

// KanaTest ra đề kiểm tra cho người đã biết Kana.
func (h *Handler) KanaTest(c echo.Context) error {
	questions, err := h.svc.KanaTest(c.Request().Context(), identity.UserID(c))
	if err != nil {
		return learning.PublicError(err)
	}
	return c.JSON(http.StatusOK, map[string]any{"questions": questions})
}

// SubmitKanaTest chấm bài kiểm tra Kana.
func (h *Handler) SubmitKanaTest(c echo.Context) error {
	var req struct {
		ID      uuid.UUID            `json:"id"`
		Answers []service.TestAnswer `json:"answers"`
	}
	if err := c.Bind(&req); err != nil {
		return err
	}
	if req.ID == uuid.Nil {
		return learning.PublicError(learning.ErrBadAnswer)
	}
	result, err := h.svc.SubmitKanaTest(c.Request().Context(), identity.UserID(c), identity.Timezone(c), req.ID, req.Answers)
	if err != nil {
		return learning.PublicError(err)
	}
	return c.JSON(http.StatusOK, map[string]any{"passed": result.Passed, "correct": result.Correct, "total": result.Total})
}
