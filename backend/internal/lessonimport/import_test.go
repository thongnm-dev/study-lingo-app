package lessonimport_test

import (
	"context"
	"encoding/json"
	"net/http"
	"os"
	"path/filepath"
	"strings"
	"testing"

	"github.com/thongnm-dev/study-lingo-app/backend/internal/apptest"
	"github.com/thongnm-dev/study-lingo-app/backend/internal/lessonimport"
	"github.com/thongnm-dev/study-lingo-app/backend/internal/modules/content"
)

type app struct {
	*apptest.App
	t     *testing.T
	media string
	token string
}

func newApp(t *testing.T, showDrafts bool) *app {
	t.Helper()
	media := t.TempDir()
	a := &app{App: apptest.New(t, content.Options{ShowDrafts: showDrafts, MediaDir: media}), t: t, media: media}
	a.token = a.SignUp("an@example.com")
	for _, lang := range []string{"en", "ja", "zh"} {
		a.call(http.MethodPut, "/enrollments/"+lang, `{}`, http.StatusOK, "", nil)
	}
	return a
}

func (a *app) call(method, path, body string, status int, code string, out any) {
	a.t.Helper()
	a.Call(a.token, method, path, body, status, code, out)
}

// load nhập các tệp có nội dung cho sẵn và trả các dòng thông báo.
func (a *app) load(files ...string) (string, error) {
	a.t.Helper()
	dir := a.t.TempDir()
	for i, data := range files {
		if err := os.WriteFile(filepath.Join(dir, string(rune('a'+i))+".yaml"), []byte(data), 0o600); err != nil {
			a.t.Fatal(err)
		}
	}
	if err := os.WriteFile(filepath.Join(dir, "book.mp3"), []byte("tiếng"), 0o600); err != nil {
		a.t.Fatal(err)
	}
	var lines []string
	importer := lessonimport.Importer{Pool: a.Pool, Catalog: a.Catalog, MediaDir: a.media, Report: func(l string) { lines = append(lines, l) }}
	err := importer.Run(context.Background(), []string{dir})
	return strings.Join(lines, "\n"), err
}

func (a *app) mustLoad(files ...string) string {
	a.t.Helper()
	report, err := a.load(files...)
	if err != nil {
		a.t.Fatalf("%v\n%s", err, report)
	}
	return report
}

func (a *app) count(query string) (n int) {
	a.t.Helper()
	if err := a.Pool.QueryRow(context.Background(), query).Scan(&n); err != nil {
		a.t.Fatal(err)
	}
	return n
}

func template(t *testing.T, name string, replace ...string) string {
	t.Helper()
	data, err := os.ReadFile("../lessonfile/testdata/" + name + ".yaml")
	if err != nil {
		t.Fatal(err)
	}
	for i := 0; i < len(replace); i += 2 {
		if !strings.Contains(string(data), replace[i]) {
			t.Fatalf("mẫu %s không chứa %q", name, replace[i])
		}
	}
	return strings.NewReplacer(replace...).Replace(string(data))
}

// secondEnglish là bài thứ hai, cần học xong bài mẫu.
func secondEnglish(t *testing.T) string {
	return template(t, "en", "slug: en-a1-mau", "slug: en-a1-mau-2", "requires: []", "requires: [en-a1-mau]", "ordinal: 1", "ordinal: 2",
		"slug: book", "slug: book-2", "slug: this-is", "slug: this-is-2", "[this-is]", "[this-is-2]", "[this-is, book]", "[this-is-2, book-2]")
}

// published đổi bài mẫu tiếng Anh thành bài đã duyệt và đã thu âm.
func published(data string) string {
	return strings.NewReplacer("status: draft", "status: published", `reviewer: ""`, "reviewer: người duyệt", `file: ""`, "file: book.mp3", `license: ""`, "license: CC0").Replace(data)
}

type unit struct {
	ID, State, Type, Track string
	Draft                  bool
	Requires               []struct{ ID, TitleVi string }
	ChapterTitleVi         string
	TextUnitID             string
	Number                 int
}

type roadmap struct {
	Level    string
	Progress struct{ Done, Total int }
	Next     *unit
	Chapters []struct{ Lessons []unit }
	Stages   []struct {
		Kana    bool
		Lessons []unit
	}
	Units []struct {
		ID    string
		Steps []unit
	}
}

type lesson struct {
	unit
	Questions []struct {
		ID, Stage, Type string
		Prompt          struct {
			PromptVi    string
			Left, Right []string
			Audio       *struct{ Text, Src string }
		}
	}
	Position   json.RawMessage
	FinishedAt *string
	Vocab      []struct {
		Headword, Written, Simplified, Audio string
		Examples                             []struct{ Text, Pinyin, Vi string }
	}
	Grammar []struct{ Pattern, TitleVi string }
	Hanzi   []struct {
		Simplified, Pinyin string
		Writable           bool
	}
	Dialogue []struct{ Text, Pinyin string }
}

func (a *app) roadmap(lang string) (r roadmap) {
	a.t.Helper()
	a.call(http.MethodGet, "/"+lang+"/roadmap", "", http.StatusOK, "", &r)
	return r
}

func (a *app) lesson(lang, id string) (l lesson) {
	a.t.Helper()
	a.call(http.MethodGet, "/"+lang+"/units/"+id, "", http.StatusOK, "", &l)
	return l
}

type result struct {
	Status          string
	Correct, Total  int
	UnlockedUnitIDs []string
}

const (
	firstTry  = "0193f0d1-7c1e-7b1a-9d61-000000000001"
	secondTry = "0193f0d1-7c1e-7b1a-9d61-000000000002"
	thirdTry  = "0193f0d1-7c1e-7b1a-9d61-000000000003"
)

// attempt tạo lượt học với các câu trả lời, theo cặp mã câu và JSON.
func attempt(id, unit, completedAt string, answers ...string) string {
	list := make([]string, 0, len(answers)/2)
	for i := 0; i < len(answers); i += 2 {
		list = append(list, `{"questionVersionId":"`+answers[i]+`","answer":`+answers[i+1]+`,"answeredAt":"2026-12-20T10:01:00Z"}`)
	}
	return `{"id":"` + id + `","unitId":"` + unit + `","startedAt":"2026-12-20T10:00:00Z","completedAt":"` + completedAt +
		`","activeSeconds":300,"answers":[` + strings.Join(list, ",") + `]}`
}

const (
	rightOrder = `{"order":["This","is","a","book"]}`
	wrongOrder = `{"order":["is","This","a","book"]}`
)

// FR-RDM-01, FR-RDM-02, FR-RDM-03, FR-RDM-04
func TestStudy_FinishingALessonOpensTheNext(t *testing.T) {
	t.Parallel()
	a := newApp(t, true)
	a.mustLoad(template(t, "en"), secondEnglish(t), template(t, "en-outline"))

	r := a.roadmap("en")
	first, second := r.Chapters[0].Lessons[0], r.Chapters[0].Lessons[1]
	if r.Level != "A1" || r.Progress.Total != 2 || r.Next == nil || r.Next.ID != first.ID || r.Next.ChapterTitleVi != "Tên chương" || !first.Draft {
		t.Fatalf("roadmap = %+v", r)
	}
	if first.State != "open" || second.State != "locked" || len(second.Requires) != 1 || second.Requires[0].ID != first.ID {
		t.Fatalf("lessons = %+v", r.Chapters[0].Lessons)
	}
	a.call(http.MethodGet, "/en/units/"+second.ID, "", http.StatusConflict, "UNIT_LOCKED", nil)

	l := a.lesson("en", first.ID)
	if len(l.Questions) != 2 || l.Questions[0].Stage != "practice" || l.Vocab[0].Headword != "book" || l.Vocab[0].Audio != "" || l.Grammar[0].TitleVi != "This is" {
		t.Fatalf("lesson = %+v", l)
	}
	practice, quiz := l.Questions[0].ID, l.Questions[1].ID

	position := "/en/units/" + first.ID + "/position"
	a.call(http.MethodPut, position, `{"position":{"step":"p1"},"savedAt":"2026-12-20T09:00:00Z"}`, http.StatusNoContent, "", nil)
	a.call(http.MethodPut, position, `{"position":{"step":"cũ"},"savedAt":"2026-12-20T08:00:00Z"}`, http.StatusNoContent, "", nil)
	if l = a.lesson("en", first.ID); l.State != "in_progress" || !strings.Contains(string(l.Position), "p1") {
		t.Fatalf("resumed = %s %s", l.State, l.Position)
	}

	var got result
	fail := attempt(firstTry, first.ID, "2026-12-20T10:05:00Z", practice, `{"text":"is"}`, quiz, wrongOrder)
	a.call(http.MethodPost, "/en/attempts", fail, http.StatusOK, "", &got)
	if got.Status != "not_passed" || got.Correct != 0 || got.Total != 1 || len(got.UnlockedUnitIDs) != 0 {
		t.Fatalf("failed attempt = %+v", got)
	}
	if l = a.lesson("en", first.ID); l.State != "in_progress" || string(l.Position) != "null" || l.FinishedAt == nil {
		t.Fatalf("after failing = %+v", l)
	}
	a.call(http.MethodPut, position, `{"position":{"step":"muộn"},"savedAt":"2026-12-20T10:04:00Z"}`, http.StatusNoContent, "", nil)
	if l = a.lesson("en", first.ID); string(l.Position) != "null" {
		t.Errorf("late position was kept: %s", l.Position)
	}

	pass := attempt(secondTry, first.ID, "2026-12-20T10:10:00Z", quiz, rightOrder)
	for range 2 { // gửi lại không được tạo lượt mới
		a.call(http.MethodPost, "/en/attempts", pass, http.StatusOK, "", &got)
		if got.Status != "completed" || got.Correct != 1 || len(got.UnlockedUnitIDs) != 1 || got.UnlockedUnitIDs[0] != second.ID {
			t.Fatalf("passed attempt = %+v", got)
		}
	}
	a.call(http.MethodPost, "/en/attempts", attempt(secondTry, first.ID, "2026-12-20T10:10:00Z", quiz, wrongOrder), http.StatusConflict, "ATTEMPT_CONFLICT", nil)
	a.call(http.MethodPost, "/en/attempts", attempt(thirdTry, first.ID, "2026-12-20T10:20:00Z", quiz, wrongOrder), http.StatusOK, "", nil)
	if n := a.count(`SELECT count(*) FROM learning.attempt`); n != 3 {
		t.Errorf("%d attempts", n)
	}
	if n := a.count(`SELECT count(*) FROM platform.learning_event WHERE type = 'unit.completed' AND local_date = '2026-12-20'`); n != 1 {
		t.Errorf("%d events", n)
	}
	r = a.roadmap("en")
	if r.Progress.Done != 1 || r.Next.ID != second.ID || r.Chapters[0].Lessons[0].State != "completed" {
		t.Errorf("roadmap after passing = %+v", r)
	}
}

func TestStudy_ChineseStepsFollowEachOther(t *testing.T) {
	t.Parallel()
	a := newApp(t, true)
	a.mustLoad(template(t, "zh"), template(t, "zh", "slug: zh-hsk1-mau", "slug: zh-hsk1-mau-2", "requires: []", "requires: [zh-hsk1-mau]", "ordinal: 1", "ordinal: 2",
		"laoshi", "laoshi-2", "chao-ai-do", "chao-ai-do-2", "chu-lao", "chu-lao-2", "simplified: 老,", "simplified: 师,", "pinyin: lǎo,", "pinyin: shī,", "hanzi: 老 }", "hanzi: 师 }"))
	r := a.roadmap("zh")
	steps := r.Units[0].Steps
	if r.Level != "HSK 1" || r.Progress.Total != 10 || r.Next.ID != steps[0].ID || r.Next.TextUnitID != r.Units[0].ID || r.Next.Number != 1 {
		t.Fatalf("roadmap = %+v", r)
	}
	if got := r.Units[1].Steps[0]; got.State != "locked" || got.Requires[0].ID != steps[4].ID {
		t.Errorf("second unit = %+v", got)
	}
	for i, step := range steps {
		l := a.lesson("zh", step.ID)
		if len(l.Dialogue) != 2 || l.Dialogue[0].Pinyin == "" || l.Type != step.Type {
			t.Fatalf("step = %+v", l)
		}
		answer := map[string]string{
			"tone": `{"choice":"1"}`, "choice": `{"choice":"học sinh"}`, "order": `{"order":["好","老师"]}`,
			"write_hanzi": `{"passed":false}`, "speak": `{"selfRating":"again"}`,
		}[l.Questions[0].Type]
		// Bỏ trống thì chưa xong bước. Làm đủ thì xong, kể cả khi sai.
		var got result
		id := "0193f0d1-7c1e-7b1a-9d61-00000000010"
		if l.Questions[0].Type != "speak" && l.Questions[0].Type != "write_hanzi" {
			a.call(http.MethodPost, "/zh/attempts", attempt(id[:len(id)-1]+"a"+string(rune('0'+i)), step.ID, "2026-12-20T10:05:00Z"), http.StatusOK, "", &got)
			if got.Status != "not_passed" {
				t.Errorf("%s without answers = %+v", step.Type, got)
			}
		}
		a.call(http.MethodPost, "/zh/attempts", attempt(id+string(rune('0'+i)), step.ID, "2026-12-20T10:06:00Z", l.Questions[0].ID, answer), http.StatusOK, "", &got)
		if got.Status != "completed" || len(got.UnlockedUnitIDs) != 1 {
			t.Errorf("%s = %+v", step.Type, got)
		}
	}
	if l := a.lesson("zh", steps[1].ID); len(l.Vocab) != 1 || l.Vocab[0].Examples[0].Pinyin == "" || len(l.Hanzi) != 0 {
		t.Errorf("words = %+v", l)
	}
	if l := a.lesson("zh", steps[3].ID); len(l.Hanzi) != 1 || !l.Hanzi[0].Writable || l.Hanzi[0].Pinyin != "lǎo" {
		t.Errorf("hanzi = %+v", l)
	}
	if got := a.roadmap("zh"); got.Next.TextUnitID != r.Units[1].ID {
		t.Errorf("next = %+v", got.Next)
	}
	var detail lesson
	a.call(http.MethodGet, "/zh/units/"+r.Units[0].ID, "", http.StatusOK, "", &detail)
	if len(detail.Dialogue) != 2 {
		t.Errorf("text unit = %+v", detail)
	}
	a.call(http.MethodPut, "/zh/units/"+r.Units[0].ID+"/position", `{"position":{},"savedAt":"2026-12-20T09:00:00Z"}`, http.StatusNotFound, "NOT_FOUND", nil)
	a.call(http.MethodGet, "/en/units/"+steps[0].ID, "", http.StatusNotFound, "NOT_FOUND", nil)
}

func TestStudy_JapaneseStages(t *testing.T) {
	t.Parallel()
	a := newApp(t, true)
	a.mustLoad(template(t, "ja-outline"), template(t, "ja"))
	r := a.roadmap("ja")
	if len(r.Stages) != 2 || !r.Stages[0].Kana || len(r.Stages[0].Lessons) != 0 || len(r.Stages[1].Lessons) != 1 {
		t.Fatalf("roadmap = %+v", r)
	}
	l := a.lesson("ja", r.Next.ID)
	if r.Next.Track == "" || l.Vocab[0].Written != "本" || len(l.Grammar) == 0 || !strings.Contains(l.Vocab[0].Examples[0].Text, "{本|ほん}") {
		t.Errorf("lesson = %+v", l)
	}
}

func TestStudy_LearnersSeeOnlyPublishedLessons(t *testing.T) {
	t.Parallel()
	a := newApp(t, false)
	a.mustLoad(template(t, "en-outline"), template(t, "en"))
	if r := a.roadmap("en"); len(r.Chapters) != 0 || r.Next != nil {
		t.Fatalf("drafts are visible: %+v", r)
	}
	a.mustLoad(published(template(t, "en-outline")), published(template(t, "en")))
	r := a.roadmap("en")
	if r.Next == nil || r.Next.Draft {
		t.Fatalf("published lesson is missing: %+v", r)
	}
	key := a.lesson("en", r.Next.ID).Vocab[0].Audio
	if data, err := os.ReadFile(filepath.Join(a.media, key)); err != nil || string(data) != "tiếng" {
		t.Errorf("audio %q: %v", key, err)
	}
	a.call(http.MethodGet, "/media/..%2fsecret.mp3", "", http.StatusNotFound, "NOT_FOUND", nil)
	a.call(http.MethodGet, "/media/00000000000000000000000000000000.mp3", "", http.StatusNotFound, "NOT_FOUND", nil)
	if _, err := a.load(template(t, "en")); err == nil || !strings.Contains(err.Error(), "published content") {
		t.Errorf("draft replaced a published lesson: %v", err)
	}
	a.call(http.MethodPut, "/enrollments/en", `{"hidden":true}`, http.StatusOK, "", nil)
	a.call(http.MethodGet, "/en/roadmap", "", http.StatusForbidden, "NOT_ENROLLED", nil)
}

func TestImport_EditingAQuestionKeepsOldAnswersValid(t *testing.T) {
	t.Parallel()
	a := newApp(t, true)
	a.mustLoad(template(t, "en-outline"), template(t, "en"))
	unit := a.roadmap("en").Next.ID
	old := a.lesson("en", unit).Questions[1].ID
	a.mustLoad(template(t, "en"))
	if got := a.lesson("en", unit).Questions[1].ID; got != old {
		t.Error("importing the same file created a new version")
	}
	a.mustLoad(template(t, "en", "Sắp xếp thành câu:", "Xếp các thẻ thành câu:"))
	if l := a.lesson("en", unit); l.Questions[1].ID == old || len(l.Questions) != 2 {
		t.Errorf("questions = %+v", l.Questions)
	}
	var got result
	a.call(http.MethodPost, "/en/attempts", attempt(firstTry, unit, "2026-12-20T10:05:00Z", old, rightOrder), http.StatusOK, "", &got)
	if got.Status != "completed" || got.Total != 1 {
		t.Errorf("attempt with the old version = %+v", got)
	}
}

func TestImport_Rejects(t *testing.T) {
	t.Parallel()
	a := newApp(t, true)
	outline := template(t, "en-outline")
	for _, tt := range []struct {
		name, want string
		files      []string
	}{
		{"thiếu chương", "import its outline first", []string{template(t, "en")}},
		{"tệp sai", "chưa hợp lệ", []string{outline, template(t, "en", "schema: 1", "schema: 2")}},
		{"cấp không có", "không có cấp", []string{strings.Replace(outline, "A1\n", "A9\n", 1)}},
		{"bài đã duyệt trong chương nháp", "still a draft", []string{outline, published(template(t, "en"))}},
		{"bài đã duyệt cần bài chưa có", "chưa được nhập", []string{published(outline), published(secondEnglish(t))}},
		{"mục học trùng bài khác", "belongs to another unit", []string{outline, template(t, "en"), template(t, "en", "slug: en-a1-mau", "slug: en-a1-mau-2", "ordinal: 1", "ordinal: 2")}},
		{"điều kiện vòng", "form a cycle", []string{outline, template(t, "en", "requires: []", "requires: [en-a1-mau-2]"), secondEnglish(t)}},
	} {
		if report, err := a.load(tt.files...); err == nil || !strings.Contains(err.Error(), tt.want) {
			t.Errorf("%s: %v\n%s", tt.name, err, report)
		}
	}
	if n := a.count(`SELECT count(*) FROM content.unit`); n != 0 {
		t.Errorf("%d units were written", n)
	}
	if report := a.mustLoad(outline, secondEnglish(t)); !strings.Contains(report, `bỏ qua điều kiện "en-a1-mau"`) {
		t.Errorf("report = %s", report)
	}
}

func TestStudy_BadRequests(t *testing.T) {
	t.Parallel()
	a := newApp(t, true)
	a.mustLoad(template(t, "en-outline"), template(t, "en"), secondEnglish(t))
	r := a.roadmap("en")
	first, second := r.Chapters[0].Lessons[0].ID, r.Chapters[0].Lessons[1].ID
	quiz := a.lesson("en", first).Questions[1].ID
	for _, tt := range []struct {
		body, code string
		status     int
	}{
		{attempt(firstTry, second, "2026-12-20T10:05:00Z"), "UNIT_LOCKED", http.StatusConflict},
		{attempt(firstTry, r.Next.ID[:35]+"0", "2026-12-20T10:05:00Z"), "NOT_FOUND", http.StatusNotFound},
		{attempt(firstTry, first, "2026-12-20T10:05:00Z", quiz, `"chữ"`), "VALIDATION_FAILED", http.StatusBadRequest},
		{attempt(firstTry, first, "2026-12-20T10:05:00Z", quiz, `{"order":"chữ"}`), "VALIDATION_FAILED", http.StatusBadRequest},
		{`{"unitId":"` + first + `"}`, "VALIDATION_FAILED", http.StatusBadRequest},
	} {
		a.call(http.MethodPost, "/en/attempts", tt.body, tt.status, tt.code, nil)
	}
	a.call(http.MethodPut, "/en/units/"+first+"/position", `{"position":[],"savedAt":"2026-12-20T09:00:00Z"}`, http.StatusBadRequest, "VALIDATION_FAILED", nil)
	a.Call("", http.MethodGet, "/en/roadmap", "", http.StatusUnauthorized, "SESSION_EXPIRED", nil)
}
