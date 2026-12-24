package lessonimport_test

import (
	"net/http"
	"strings"
	"testing"
	"time"
)

type cards struct {
	Read, Write *struct {
		DueAt    time.Time
		Strength int
	}
}

type character struct {
	ID, Script, Symbol, Romaji, Group, Row, Column, MnemonicVi, HanViet string
	On, Kun                                                             []string
	Cards                                                               cards
	Words                                                               []struct{ Written, Vi string }
	Lesson                                                              unit
}

type scriptDue struct {
	Total  int
	Counts map[string]int
	NextAt *time.Time
	Cards  []struct {
		CardID, Kind string
		Kana, Kanji  *character
		Reading      *struct {
			Options []string
			Answer  string
		}
	}
}

func (a *app) characters(path string) map[string]character {
	a.t.Helper()
	var out struct{ Items []character }
	a.call(http.MethodGet, path, "", http.StatusOK, "", &out)
	all := map[string]character{}
	for _, c := range out.Items {
		all[c.Symbol] = c
	}
	return all
}

func (a *app) scriptDue() (d scriptDue) {
	a.t.Helper()
	a.call(http.MethodGet, "/ja/script/reviews/due", "", http.StatusOK, "", &d)
	return d
}

func handwriting(id, item, passed string) string {
	return `{"id":"` + id + `","itemId":"` + item + `","passed":` + passed + `,"usedHint":false,"tries":1,"issues":["sai-huong"],` +
		`"evaluatorVersion":"ja-0.1","strokeDataVersion":"ja-1","writtenAt":"` + time.Now().UTC().Format(time.RFC3339) + `"}`
}

// tomorrow kéo mọi thẻ về trước một ngày.
func (a *app) tomorrow() {
	a.count(`WITH moved AS (UPDATE learning.review_card SET due_at = due_at - interval '1 day' RETURNING 1) SELECT count(*) FROM moved`)
}

// kanaLesson là bài mẫu đổi thành bài chữ viết của chặng Kana.
func kanaLesson(t *testing.T, more ...string) string {
	return template(t, "ja", append([]string{
		"stage: ja-n5-chang-mau", "stage: ja-n5-s0-kana", "track: grammar", "track: script", "slug: ja-n5-mau", "slug: ja-n5-kana-a",
		"kana: []", "kana: [{ slug: kana-ho, script: hiragana, symbol: ほ, romaji: ho, audio: k-ho, mnemonic_vi: Mẹo }]",
		"audio: #", "audio:\n  - { id: k-ho, text: ほ, voice: Tokyo, file: \"\", license: \"\" }\n  #",
	}, more...)...)
}

// FR-JA-01, FR-JA-02
func TestKana_ChartIsReadyWithoutLessons(t *testing.T) {
	t.Parallel()
	a := newApp(t, false)
	chart := a.characters("/ja/kana")
	groups := map[string]int{}
	for _, k := range chart {
		groups[k.Script+" "+k.Group]++
	}
	want := map[string]int{
		"hiragana basic": 46, "hiragana voiced": 25, "hiragana combo": 33,
		"katakana basic": 46, "katakana voiced": 25, "katakana combo": 33, "katakana loanword": 16,
	}
	for group, n := range want {
		if groups[group] != n {
			t.Errorf("%s: %d characters, want %d", group, groups[group], n)
		}
	}
	for symbol, want := range map[string]string{"し": "shi sa i", "ん": "n n a", "ギョ": "gyo gya o", "ヅ": "zu da u", "ティ": "ti ti i"} {
		if k := chart[symbol]; k.Romaji+" "+k.Row+" "+k.Column != want {
			t.Errorf("%s = %+v", symbol, k)
		}
	}
}

func TestKana_LessonLinksTheChart(t *testing.T) {
	t.Parallel()
	a := newApp(t, true)
	a.mustLoad(template(t, "ja-outline"), kanaLesson(t))
	ho := a.characters("/ja/kana")["ほ"]
	if len(ho.Words) != 1 || ho.Words[0].Written != "本" || ho.MnemonicVi != "" {
		t.Errorf("ho = %+v", ho)
	}
	if n := a.count(`SELECT count(*) FROM lang_ja.kana k JOIN content.item i ON i.id = k.item_id WHERE i.status = 'published'`); n != 224 {
		t.Errorf("%d published kana", n)
	}
	for _, bad := range [][]string{{"symbol: ほ, romaji: ho", "symbol: ほ, romaji: hoo"}, {"symbol: ほ, romaji: ho", "symbol: ほほ, romaji: hoho", "text: ほ,", "text: ほほ,"}} {
		lesson := strings.NewReplacer(bad...).Replace(kanaLesson(t))
		if _, err := a.load(template(t, "ja-outline"), lesson); err == nil || !strings.Contains(err.Error(), "bảng Kana") {
			t.Errorf("%s: %v", bad[1], err)
		}
	}
}

// FR-JA-03
func TestKanji_ListComesFromLessons(t *testing.T) {
	t.Parallel()
	a := newApp(t, true)
	a.mustLoad(template(t, "ja-outline"), template(t, "ja"))
	hon := a.characters("/ja/kanji")["本"]
	if len(hon.On) != 1 || hon.HanViet != "bản" || len(hon.Words) != 1 || hon.Lesson.ID == "" || hon.Cards.Read != nil {
		t.Errorf("kanji = %+v", hon)
	}
	var data struct {
		Version, License string
		Rivals           map[string][]string
		Chars            map[string][][][]float64
	}
	a.call(http.MethodGet, "/ja/strokes?symbols=%E6%9C%AC%E3%82%B7%F0%A0%80%80", "", http.StatusOK, "", &data)
	if len(data.Chars["本"]) != 5 || len(data.Chars["シ"]) != 3 || len(data.Chars["ツ"]) != 3 || len(data.Rivals) != 2 || data.Version == "" || data.License == "" {
		t.Errorf("strokes = %+v", data.Rivals)
	}
}

// FR-JA-04, FR-JA-05
func TestHandwriting_PassingFillsTheScriptSchedule(t *testing.T) {
	t.Parallel()
	a := newApp(t, false)
	chart := a.characters("/ja/kana")
	a.call(http.MethodPost, "/ja/handwriting", handwriting(firstTry, chart["シ"].ID, "false"), http.StatusNoContent, "", nil)
	if n := a.count(`SELECT count(*) FROM learning.review_card`); n != 0 {
		t.Fatalf("failed writing created %d cards", n)
	}
	for range 2 { // gửi lại không tính hai lần
		a.call(http.MethodPost, "/ja/handwriting", handwriting(secondTry, chart["シ"].ID, "true"), http.StatusNoContent, "", nil)
	}
	if n := a.count(`SELECT count(*) FROM learning.handwriting_attempt`); n != 2 {
		t.Errorf("%d attempts", n)
	}
	if got := a.scriptDue(); got.Total != 0 || got.NextAt == nil || got.Cards == nil {
		t.Fatalf("on the same day = %+v", got)
	}
	a.tomorrow()
	got := a.scriptDue()
	if got.Total != 2 || got.Counts["katakana"] != 1 || got.Cards[0].Kind != "read" || got.Cards[1].Kind != "write" {
		t.Fatalf("a day later = %+v", got)
	}
	read := got.Cards[0].Reading
	if len(read.Options) != 4 || read.Answer != "shi" || !strings.Contains(strings.Join(read.Options, " "), "tsu") || got.Cards[1].Reading != nil {
		t.Errorf("reading = %+v", read)
	}
	// Ôn chữ không lẫn vào ôn từ và mẫu câu.
	var general due
	a.call(http.MethodGet, "/ja/reviews/due", "", http.StatusOK, "", &general)
	if general.Total != 0 {
		t.Errorf("general review = %+v", general)
	}
	a.call(http.MethodPost, "/ja/reviews", answered(thirdTry, got.Cards[0].CardID, "3", time.Now().UTC().Format(time.RFC3339)), http.StatusNoContent, "", nil)
	if c := a.characters("/ja/kana")["シ"].Cards; c.Read.Strength != 1 || c.Write.Strength != 0 {
		t.Errorf("cards = %+v", c)
	}
}

func TestHandwriting_Rejects(t *testing.T) {
	t.Parallel()
	a := newApp(t, true)
	a.mustLoad(template(t, "ja-outline"), template(t, "ja"))
	chart, word := a.characters("/ja/kana"), a.library("/ja/vocabulary")[0].ID
	a.call(http.MethodPost, "/ja/handwriting", handwriting(firstTry, chart["きゃ"].ID, "true"), http.StatusBadRequest, "VALIDATION_FAILED", nil)
	a.call(http.MethodPost, "/ja/handwriting", handwriting(firstTry, word, "true"), http.StatusBadRequest, "VALIDATION_FAILED", nil)
	a.call(http.MethodPost, "/ja/handwriting", handwriting(firstTry, firstTry, "true"), http.StatusNotFound, "NOT_FOUND", nil)
	a.call(http.MethodPost, "/ja/handwriting", `{}`, http.StatusBadRequest, "VALIDATION_FAILED", nil)
	a.call(http.MethodPost, "/zh/handwriting", `{}`, http.StatusNotFound, "NOT_FOUND", nil)
	a.call(http.MethodPut, "/enrollments/ja", `{"hidden":true}`, http.StatusOK, "", nil)
	a.call(http.MethodPost, "/ja/handwriting", handwriting(firstTry, chart["シ"].ID, "true"), http.StatusForbidden, "NOT_ENROLLED", nil)
	for _, path := range []string{"/ja/kana", "/ja/kanji", "/ja/kana-test", "/ja/script/reviews/due"} {
		a.call(http.MethodGet, path, "", http.StatusForbidden, "NOT_ENROLLED", nil)
	}
}

func TestScriptLesson_PassingAddsReadAndWriteCards(t *testing.T) {
	t.Parallel()
	a := newApp(t, true)
	a.mustLoad(template(t, "ja-outline"), kanaLesson(t))
	id := a.roadmap("ja").Next.ID
	quiz := a.lesson("ja", id).Questions[1].ID
	a.call(http.MethodPost, "/ja/attempts", attempt(firstTry, id, "2026-12-20T10:05:00Z", quiz, `{"choice":"Đây là quyển sách."}`), http.StatusOK, "", nil)
	if n := a.count(`SELECT count(*) FROM learning.review_card WHERE facet = 'recall'`); n != 2 {
		t.Errorf("%d word and grammar cards", n)
	}
	due := a.scriptDue()
	if due.Total != 4 || due.Counts["hiragana"] != 1 || due.Counts["kanji"] != 1 {
		t.Fatalf("due = %+v", due)
	}
	for _, c := range due.Cards {
		if c.Kanji != nil && c.Kind == "read" && c.Reading.Answer != "bản: sách, gốc" {
			t.Errorf("reading = %+v", c.Reading)
		}
	}
}

// FR-JA-01
func TestKanaTest_PassingSkipsTheKanaStage(t *testing.T) {
	t.Parallel()
	a := newApp(t, true)
	a.mustLoad(template(t, "ja-outline"), kanaLesson(t))
	chart := map[string]string{}
	for _, k := range a.characters("/ja/kana") {
		chart[k.ID] = k.Romaji
	}
	var test struct {
		Questions []struct {
			ItemID  string
			Options []string
		}
	}
	a.call(http.MethodGet, "/ja/kana-test", "", http.StatusOK, "", &test)
	if len(test.Questions) != 20 {
		t.Fatalf("%d questions", len(test.Questions))
	}
	answers := func(id string, wrong int) string {
		var list []string
		for i, q := range test.Questions {
			romaji := chart[q.ItemID]
			if !strings.Contains(" "+strings.Join(q.Options, " ")+" ", " "+romaji+" ") || len(q.Options) != 4 {
				t.Errorf("options %v do not contain %s", q.Options, romaji)
			}
			if i < wrong {
				romaji = "x"
			}
			list = append(list, `{"itemId":"`+q.ItemID+`","romaji":"`+romaji+`"}`)
		}
		return `{"id":"` + id + `","answers":[` + strings.Join(list, ",") + `]}`
	}
	var result struct {
		Passed         bool
		Correct, Total int
	}
	a.call(http.MethodPost, "/ja/kana-test", `{"id":"`+firstTry+`","answers":[]}`, http.StatusBadRequest, "VALIDATION_FAILED", nil)
	a.call(http.MethodPost, "/ja/kana-test", answers(firstTry, 3), http.StatusOK, "", &result)
	if result.Passed || result.Correct != 17 || a.roadmap("ja").Progress.Done != 0 {
		t.Fatalf("result = %+v", result)
	}
	for range 2 {
		a.call(http.MethodPost, "/ja/kana-test", answers(secondTry, 2), http.StatusOK, "", &result)
	}
	if !result.Passed || result.Correct != 18 || a.roadmap("ja").Progress.Done != 1 {
		t.Fatalf("result = %+v", result)
	}
	if n := a.count(`SELECT count(*) FROM learning.review_card WHERE facet = 'read'`); n != 92 {
		t.Errorf("%d cards", n)
	}
	if n := a.count(`SELECT count(*) FROM (SELECT due_at FROM learning.review_card GROUP BY due_at HAVING count(*) <= 4) d`); n != 28 {
		t.Errorf("cards spread over %d days", n)
	}
	if n := a.count(`SELECT count(*) FROM learning.enrollment WHERE settings @> '{"knowsKana": true}'`); n != 1 {
		t.Error("enrollment does not remember the result")
	}
}
