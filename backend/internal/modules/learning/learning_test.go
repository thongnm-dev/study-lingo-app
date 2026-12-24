package learning_test

import (
	"net/http"
	"strings"
	"testing"

	"github.com/thongnm-dev/study-lingo-app/backend/internal/apptest"
	"github.com/thongnm-dev/study-lingo-app/backend/internal/modules/content"
)

type enrollment struct {
	Lang, Level, Reason string
	DailyMinutes        int
	KnowsKana, Hidden   bool
	LastOpenedAt        *string
}

type list struct{ Items []enrollment }

// FR-ACC-04, FR-ACC-05
func TestLearning_AddLanguageAndChangeGoal(t *testing.T) {
	t.Parallel()
	a := apptest.New(t, content.Options{})
	token := a.SignUp("an@example.com")
	var all list
	a.Call(token, http.MethodGet, "/enrollments", "", http.StatusOK, "", &all)
	if len(all.Items) != 0 {
		t.Fatalf("new account has %+v", all)
	}
	var got enrollment
	a.Call(token, http.MethodPut, "/enrollments/ja", `{"reason":"exam","dailyMinutes":20,"knowsKana":true}`, http.StatusOK, "", &got)
	if want := (enrollment{Lang: "ja", Level: "N5", Reason: "exam", DailyMinutes: 20, KnowsKana: true}); got != want {
		t.Errorf("got %+v, want %+v", got, want)
	}
	a.Call(token, http.MethodPut, "/enrollments/ja", `{"dailyMinutes":5}`, http.StatusOK, "", &got)
	if want := (enrollment{Lang: "ja", Level: "N5", Reason: "exam", DailyMinutes: 5, KnowsKana: true}); got != want {
		t.Errorf("changed goal: got %+v, want %+v", got, want)
	}
	got = enrollment{}
	a.Call(token, http.MethodPut, "/enrollments/zh", `{}`, http.StatusOK, "", &got)
	if want := (enrollment{Lang: "zh", Level: "HSK 1", DailyMinutes: 10}); got != want {
		t.Errorf("defaults: got %+v, want %+v", got, want)
	}
}

func TestLearning_HidingKeepsTheGoal(t *testing.T) {
	t.Parallel()
	a := apptest.New(t, content.Options{})
	token := a.SignUp("an@example.com")
	a.Call(token, http.MethodPut, "/enrollments/en", `{"dailyMinutes":20,"reason":"work"}`, http.StatusOK, "", nil)
	a.Call(token, http.MethodPost, "/enrollments/en/open", "", http.StatusNoContent, "", nil)
	a.Call(token, http.MethodPut, "/enrollments/en", `{"hidden":true}`, http.StatusOK, "", nil)
	a.Call(token, http.MethodPost, "/enrollments/en/open", "", http.StatusForbidden, "NOT_ENROLLED", nil)
	var got enrollment
	a.Call(token, http.MethodPut, "/enrollments/en", `{"hidden":false}`, http.StatusOK, "", &got)
	if got.Hidden || got.DailyMinutes != 20 || got.Reason != "work" || got.LastOpenedAt == nil {
		t.Errorf("restored = %+v", got)
	}
}

func TestLearning_LastOpenedComesFirst(t *testing.T) {
	t.Parallel()
	a := apptest.New(t, content.Options{})
	token := a.SignUp("an@example.com")
	for _, lang := range []string{"en", "ja", "zh"} {
		a.Call(token, http.MethodPut, "/enrollments/"+lang, `{}`, http.StatusOK, "", nil)
	}
	a.Call(token, http.MethodPost, "/enrollments/en/open", "", http.StatusNoContent, "", nil)
	a.Call(token, http.MethodPost, "/enrollments/zh/open", "", http.StatusNoContent, "", nil)
	var all list
	a.Call(token, http.MethodGet, "/enrollments", "", http.StatusOK, "", &all)
	var order []string
	for _, e := range all.Items {
		order = append(order, e.Lang)
	}
	if got := strings.Join(order, " "); got != "zh en ja" {
		t.Errorf("order = %s", got)
	}
}

func TestLearning_Rejects(t *testing.T) {
	t.Parallel()
	a := apptest.New(t, content.Options{})
	an, binh := a.SignUp("an@example.com"), a.SignUp("binh@example.com")
	for _, tt := range []struct {
		lang, body string
		status     int
		code       string
	}{
		{"fr", `{}`, http.StatusNotFound, "NOT_FOUND"},
		{"ja", `{"level":"N1"}`, http.StatusBadRequest, "VALIDATION_FAILED"},
		{"ja", `{"level":"A1"}`, http.StatusBadRequest, "VALIDATION_FAILED"},
		{"ja", `{"dailyMinutes":0}`, http.StatusBadRequest, "VALIDATION_FAILED"},
		{"ja", `{"reason":"khac"}`, http.StatusBadRequest, "VALIDATION_FAILED"},
		{"zh", `{"knowsKana":true}`, http.StatusBadRequest, "VALIDATION_FAILED"},
	} {
		a.Call(an, http.MethodPut, "/enrollments/"+tt.lang, tt.body, tt.status, tt.code, nil)
	}
	a.Call("", http.MethodPut, "/enrollments/ja", `{}`, http.StatusUnauthorized, "SESSION_EXPIRED", nil)
	a.Call(an, http.MethodPut, "/enrollments/ja", `{}`, http.StatusOK, "", nil)
	var others list
	a.Call(binh, http.MethodGet, "/enrollments", "", http.StatusOK, "", &others)
	if len(others.Items) != 0 {
		t.Errorf("another account sees %+v", others)
	}
}

func TestContent_OnlyFirstLevelIsOpen(t *testing.T) {
	t.Parallel()
	a := apptest.New(t, content.Options{})
	token := a.SignUp("an@example.com")
	var catalog struct {
		Items []struct {
			Lang   string
			Levels []struct {
				Code string
				Open bool
			}
		}
	}
	a.Call(token, http.MethodGet, "/languages", "", http.StatusOK, "", &catalog)
	first := map[string]string{"en": "A1", "ja": "N5", "zh": "HSK 1"}
	count := map[string]int{"en": 6, "ja": 5, "zh": 6}
	if len(catalog.Items) != 3 {
		t.Fatalf("catalog = %+v", catalog)
	}
	for _, l := range catalog.Items {
		if len(l.Levels) != count[l.Lang] {
			t.Errorf("%s has %d levels", l.Lang, len(l.Levels))
		}
		for _, level := range l.Levels {
			if level.Open != (level.Code == first[l.Lang]) {
				t.Errorf("%s %s open = %v", l.Lang, level.Code, level.Open)
			}
		}
	}
}
