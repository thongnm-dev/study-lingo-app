package lessonimport_test

import (
	"net/http"
	"strings"
	"testing"
	"time"
)

type libraryItem struct {
	ID, Headword, Written, Simplified, TitleVi, Pattern, Search string
	Card                                                        *struct {
		DueAt    time.Time
		Strength int
	}
	Lesson    unit
	Questions []struct{ ID, Stage string }
	// Chữ trong từ và từ liên quan, chỉ tiếng Nhật và tiếng Trung có.
	Characters []struct{ Symbol, Simplified string }
	Related    []struct{ Written, Simplified string }
}

type due struct {
	Total int
	Cards []struct {
		CardID, Kind string
		Days         []int
		Vocab        *struct{ Headword string }
		Grammar      *struct{ TitleVi string }
	}
}

type summary struct {
	Vocab, Grammar int
	NextAt         *time.Time
}

func (a *app) library(path string) []libraryItem {
	a.t.Helper()
	var out struct{ Items []libraryItem }
	a.call(http.MethodGet, path, "", http.StatusOK, "", &out)
	return out.Items
}

func (a *app) item(path string) (i libraryItem) {
	a.t.Helper()
	a.call(http.MethodGet, path, "", http.StatusOK, "", &i)
	return i
}

func (a *app) due() (d due) {
	a.t.Helper()
	a.call(http.MethodGet, "/en/reviews/due", "", http.StatusOK, "", &d)
	return d
}

func (a *app) summary() (s summary) {
	a.t.Helper()
	a.call(http.MethodGet, "/en/reviews/summary", "", http.StatusOK, "", &s)
	return s
}

func answered(id, card, rating, at string) string {
	return `{"reviews":[{"id":"` + id + `","cardId":"` + card + `","rating":` + rating + `,"reviewedAt":"` + at + `"}]}`
}

// FR-GRM-01, FR-GRM-02, FR-VOC-01, FR-VOC-02
func TestLibrary_IsOpenBeforeTheLesson(t *testing.T) {
	t.Parallel()
	a := newApp(t, true)
	a.mustLoad(template(t, "en-outline"), template(t, "en"), secondEnglish(t))
	words, points := a.library("/en/vocabulary"), a.library("/en/grammar")
	if len(words) != 2 || len(points) != 2 {
		t.Fatalf("%d words, %d points", len(words), len(points))
	}
	if w := words[1]; w.Headword != "book" || w.Card != nil || w.Lesson.State != "locked" || w.Lesson.ChapterTitleVi != "Tên chương" || !strings.Contains(w.Search, "book") {
		t.Errorf("word = %+v", w)
	}
	// Ngữ pháp luôn mở, kể cả khi bài dạy nó còn khóa.
	if p := a.item("/en/grammar/" + points[1].ID); p.TitleVi != "This is" || len(p.Questions) != 2 || p.Questions[0].Stage != "practice" {
		t.Errorf("point = %+v", p)
	}
	if w := a.item("/en/vocabulary/" + words[0].ID); w.Headword != "book" {
		t.Errorf("word = %+v", w)
	}
	a.call(http.MethodGet, "/en/vocabulary/"+points[0].ID, "", http.StatusNotFound, "NOT_FOUND", nil)
	a.call(http.MethodGet, "/en/grammar/"+words[0].ID, "", http.StatusNotFound, "NOT_FOUND", nil)
	a.call(http.MethodGet, "/ja/vocabulary/"+words[0].ID, "", http.StatusNotFound, "NOT_FOUND", nil)
}

func TestLibrary_JapaneseAndChineseCharacters(t *testing.T) {
	t.Parallel()
	a := newApp(t, true)
	a.mustLoad(template(t, "ja-outline"), template(t, "ja"), template(t, "zh"), template(t, "zh", "slug: zh-hsk1-mau", "slug: zh-hsk1-mau-2", "ordinal: 1", "ordinal: 2",
		"laoshi", "laoshi-2", "chao-ai-do", "chao-ai-do-2", "chu-lao", "chu-lao-2", "simplified: 老,", "simplified: 师,", "pinyin: lǎo,", "pinyin: shī,", "hanzi: 老 }", "hanzi: 师 }"))
	ja := a.library("/ja/vocabulary")
	if len(ja) != 1 || !strings.Contains(ja[0].Search, "hon") {
		t.Fatalf("japanese = %+v", ja)
	}
	if w := a.item("/ja/vocabulary/" + ja[0].ID); len(w.Characters) != 1 || w.Characters[0].Symbol != "本" || len(w.Related) != 0 {
		t.Errorf("word = %+v", w)
	}
	zh := a.library("/zh/vocabulary")
	if len(zh) != 2 || !strings.Contains(zh[0].Search, "laoshi") || zh[0].Lesson.TextUnitID == "" || zh[0].Lesson.Number != 2 {
		t.Fatalf("chinese = %+v", zh)
	}
	if w := a.item("/zh/vocabulary/" + zh[0].ID); w.Simplified != "老师" || len(w.Characters) != 2 || len(w.Related) != 1 {
		t.Errorf("word = %+v", w)
	}
	if points := a.library("/zh/grammar"); len(points) != 2 || len(a.item("/zh/grammar/"+points[0].ID).Questions) != 2 {
		t.Errorf("points = %+v", points)
	}
	if points := a.library("/ja/grammar"); len(points) != 1 {
		t.Errorf("points = %+v", points)
	}
}

// FR-REV-01
func TestReview_FinishingALessonFillsTheSchedule(t *testing.T) {
	t.Parallel()
	a := newApp(t, true)
	a.mustLoad(template(t, "en-outline"), template(t, "en"))
	first := a.roadmap("en").Next.ID
	quiz := a.lesson("en", first).Questions[1].ID
	if got := a.summary(); got.Vocab+got.Grammar != 0 || got.NextAt != nil {
		t.Fatalf("empty schedule = %+v", got)
	}
	a.call(http.MethodPost, "/en/attempts", attempt(firstTry, first, "2026-12-20T10:05:00Z", quiz, wrongOrder), http.StatusOK, "", nil)
	if n := a.count(`SELECT count(*) FROM learning.review_card`); n != 0 {
		t.Fatalf("failed lesson created %d cards", n)
	}
	pass := attempt(secondTry, first, time.Now().UTC().Format(time.RFC3339), quiz, rightOrder)
	a.call(http.MethodPost, "/en/attempts", pass, http.StatusOK, "", nil)
	if got := a.summary(); got.Vocab+got.Grammar != 0 || got.NextAt == nil || !got.NextAt.After(time.Now()) {
		t.Fatalf("on the same day = %+v", got)
	}
	if w := a.library("/en/vocabulary")[0]; w.Card == nil || w.Card.Strength != 0 {
		t.Errorf("word = %+v", w)
	}
	a.count(`WITH moved AS (UPDATE learning.review_card SET due_at = due_at - interval '1 day' RETURNING 1) SELECT count(*) FROM moved`)
	if got := a.summary(); got.Vocab != 1 || got.Grammar != 1 {
		t.Fatalf("a day later = %+v", got)
	}
	d := a.due()
	if d.Total != 2 || len(d.Cards) != 2 {
		t.Fatalf("due = %+v", d)
	}
	for _, c := range d.Cards {
		if len(c.Days) != 4 || c.Days[0] < 1 || (c.Kind == "vocab") != (c.Vocab != nil) || (c.Kind == "grammar") != (c.Grammar != nil) {
			t.Errorf("card = %+v", c)
		}
	}
}

func TestReview_RecordsOnceAndMovesTheSchedule(t *testing.T) {
	t.Parallel()
	a := newApp(t, true)
	a.mustLoad(template(t, "en-outline"), template(t, "en"))
	word := a.library("/en/vocabulary")[0].ID
	for range 2 { // lưu lại không đổi lịch
		a.call(http.MethodPost, "/en/saved-items", `{"itemId":"`+word+`"}`, http.StatusNoContent, "", nil)
	}
	card := a.due().Cards[0].CardID
	other := a.SignUp("binh@example.com")
	a.Call(other, http.MethodPut, "/enrollments/en", `{}`, http.StatusOK, "", nil)
	a.Call(other, http.MethodPost, "/en/reviews", answered(thirdTry, card, "3", "2026-12-20T10:00:00Z"), http.StatusNoContent, "", nil)
	if n := a.count(`SELECT count(*) FROM learning.review_log`); n != 0 {
		t.Fatal("another account reviewed the card")
	}
	for range 2 { // gửi lại không tính hai lần
		a.call(http.MethodPost, "/en/reviews", answered(firstTry, card, "3", "2099-01-01T00:00:00Z"), http.StatusNoContent, "", nil)
	}
	after := a.item("/en/vocabulary/" + word).Card
	if after == nil || after.Strength != 1 || after.DueAt.Before(time.Now().AddDate(0, 0, 1)) || after.DueAt.After(time.Now().AddDate(0, 0, 10)) {
		t.Fatalf("card = %+v", after)
	}
	// Kết quả tới muộn được ghi lại nhưng không kéo lùi lịch.
	a.call(http.MethodPost, "/en/reviews", answered(secondTry, card, "1", "2026-12-20T10:00:00Z"), http.StatusNoContent, "", nil)
	if got := a.item("/en/vocabulary/" + word).Card; !got.DueAt.Equal(after.DueAt) {
		t.Errorf("late review moved the card to %s", got.DueAt)
	}
	if n := a.count(`SELECT count(*) FROM learning.review_log`); n != 2 {
		t.Errorf("%d reviews", n)
	}
	if n := a.count(`SELECT count(*) FROM platform.learning_event WHERE type = 'review.batch_recorded'`); n != 2 {
		t.Errorf("%d events", n)
	}
	if got := a.due(); got.Total != 0 || got.Cards == nil {
		t.Errorf("due = %+v", got)
	}
}

func TestReview_Rejects(t *testing.T) {
	t.Parallel()
	a := newApp(t, true)
	a.mustLoad(template(t, "en-outline"), template(t, "en"), template(t, "ja-outline"), template(t, "ja"))
	word, unit := a.library("/en/vocabulary")[0].ID, a.roadmap("en").Next.ID
	a.call(http.MethodPost, "/ja/saved-items", `{"itemId":"`+word+`"}`, http.StatusNotFound, "NOT_FOUND", nil)
	a.call(http.MethodPost, "/en/saved-items", `{"itemId":"`+unit+`"}`, http.StatusNotFound, "NOT_FOUND", nil)
	a.call(http.MethodPost, "/en/reviews", answered(firstTry, unit, "5", "2026-12-20T10:00:00Z"), http.StatusBadRequest, "VALIDATION_FAILED", nil)
	a.call(http.MethodPost, "/en/reviews", `{"reviews":[{"rating":1}]}`, http.StatusBadRequest, "VALIDATION_FAILED", nil)
	a.call(http.MethodPut, "/enrollments/en", `{"hidden":true}`, http.StatusOK, "", nil)
	for _, path := range []string{"/en/vocabulary", "/en/grammar", "/en/reviews/due", "/en/reviews/summary"} {
		a.call(http.MethodGet, path, "", http.StatusForbidden, "NOT_ENROLLED", nil)
	}
	a.call(http.MethodPost, "/en/reviews", answered(firstTry, unit, "3", "2026-12-20T10:00:00Z"), http.StatusForbidden, "NOT_ENROLLED", nil)
	a.Call("", http.MethodGet, "/en/vocabulary", "", http.StatusUnauthorized, "SESSION_EXPIRED", nil)
}
