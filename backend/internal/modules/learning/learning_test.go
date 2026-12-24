package learning_test

import (
	"context"
	"encoding/json"
	"net/http"
	"net/http/httptest"
	"regexp"
	"strings"
	"testing"

	"github.com/jackc/pgx/v5/pgxpool"
	"github.com/labstack/echo/v4"
	"github.com/rs/zerolog"

	"github.com/thongnm-dev/study-lingo-app/backend/internal/modules/content"
	"github.com/thongnm-dev/study-lingo-app/backend/internal/modules/identity"
	"github.com/thongnm-dev/study-lingo-app/backend/internal/modules/learning"
	"github.com/thongnm-dev/study-lingo-app/backend/internal/platform/database/dbtest"
	"github.com/thongnm-dev/study-lingo-app/backend/internal/platform/queue"
	"github.com/thongnm-dev/study-lingo-app/backend/internal/server"
)

type app struct {
	t    *testing.T
	pool *pgxpool.Pool
	http *echo.Echo
}

func newApp(t *testing.T) *app {
	t.Helper()
	pool := dbtest.New(t)
	jobs, err := queue.NewInserter(pool)
	if err != nil {
		t.Fatal(err)
	}
	accounts, err := identity.New(pool, jobs, true)
	if err != nil {
		t.Fatal(err)
	}
	catalog := content.New(pool, accounts.SignedIn())
	study := learning.New(pool, catalog, accounts.SignedIn())
	return &app{t: t, pool: pool, http: server.New(pool, zerolog.Nop(), accounts.Routes, catalog.Routes, study.Routes)}
}

// call gửi yêu cầu, kiểm tra mã HTTP và mã lỗi, rồi đọc JSON vào out nếu out khác nil.
func (a *app) call(token, method, path, body string, status int, code string, out any) {
	a.t.Helper()
	req := httptest.NewRequest(method, "/v1"+path, strings.NewReader(body))
	req.Header.Set("Content-Type", "application/json")
	if token != "" {
		req.Header.Set("Authorization", "Bearer "+token)
	}
	rec := httptest.NewRecorder()
	a.http.ServeHTTP(rec, req)
	var failure struct{ Error struct{ Code string } }
	if rec.Body.Len() > 0 {
		if err := json.Unmarshal(rec.Body.Bytes(), &failure); err != nil {
			a.t.Fatal(err)
		}
	}
	if rec.Code != status || failure.Error.Code != code {
		a.t.Fatalf("%s %s: got %d %s, want %d %q", method, path, rec.Code, rec.Body, status, code)
	}
	if out != nil {
		if err := json.Unmarshal(rec.Body.Bytes(), out); err != nil {
			a.t.Fatal(err)
		}
	}
}

var sixDigits = regexp.MustCompile(`\b\d{6}\b`)

func (a *app) signUp(email string) string {
	a.t.Helper()
	var res struct{ VerificationToken, Token string }
	a.call("", http.MethodPost, "/auth/register",
		`{"email":"`+email+`","password":"mat-khau-1","ageConfirmed":true,"acceptTerms":true}`, http.StatusAccepted, "", &res)
	var body string
	if err := a.pool.QueryRow(context.Background(),
		`SELECT args->>'body' FROM queue.river_job WHERE args->>'to' = $1 ORDER BY id DESC LIMIT 1`, email).Scan(&body); err != nil {
		a.t.Fatal(err)
	}
	a.call("", http.MethodPost, "/auth/verify-email",
		`{"verificationToken":"`+res.VerificationToken+`","code":"`+sixDigits.FindString(body)+`","platform":"ios"}`, http.StatusCreated, "", &res)
	return res.Token
}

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
	a := newApp(t)
	token := a.signUp("an@example.com")
	var all list
	a.call(token, http.MethodGet, "/enrollments", "", http.StatusOK, "", &all)
	if len(all.Items) != 0 {
		t.Fatalf("new account has %+v", all)
	}
	var got enrollment
	a.call(token, http.MethodPut, "/enrollments/ja", `{"reason":"exam","dailyMinutes":20,"knowsKana":true}`, http.StatusOK, "", &got)
	if want := (enrollment{Lang: "ja", Level: "N5", Reason: "exam", DailyMinutes: 20, KnowsKana: true}); got != want {
		t.Errorf("got %+v, want %+v", got, want)
	}
	a.call(token, http.MethodPut, "/enrollments/ja", `{"dailyMinutes":5}`, http.StatusOK, "", &got)
	if want := (enrollment{Lang: "ja", Level: "N5", Reason: "exam", DailyMinutes: 5, KnowsKana: true}); got != want {
		t.Errorf("changed goal: got %+v, want %+v", got, want)
	}
	got = enrollment{}
	a.call(token, http.MethodPut, "/enrollments/zh", `{}`, http.StatusOK, "", &got)
	if want := (enrollment{Lang: "zh", Level: "HSK 1", DailyMinutes: 10}); got != want {
		t.Errorf("defaults: got %+v, want %+v", got, want)
	}
}

func TestLearning_HidingKeepsTheGoal(t *testing.T) {
	t.Parallel()
	a := newApp(t)
	token := a.signUp("an@example.com")
	a.call(token, http.MethodPut, "/enrollments/en", `{"dailyMinutes":20,"reason":"work"}`, http.StatusOK, "", nil)
	a.call(token, http.MethodPost, "/enrollments/en/open", "", http.StatusNoContent, "", nil)
	a.call(token, http.MethodPut, "/enrollments/en", `{"hidden":true}`, http.StatusOK, "", nil)
	a.call(token, http.MethodPost, "/enrollments/en/open", "", http.StatusForbidden, "NOT_ENROLLED", nil)
	var got enrollment
	a.call(token, http.MethodPut, "/enrollments/en", `{"hidden":false}`, http.StatusOK, "", &got)
	if got.Hidden || got.DailyMinutes != 20 || got.Reason != "work" || got.LastOpenedAt == nil {
		t.Errorf("restored = %+v", got)
	}
}

func TestLearning_LastOpenedComesFirst(t *testing.T) {
	t.Parallel()
	a := newApp(t)
	token := a.signUp("an@example.com")
	for _, lang := range []string{"en", "ja", "zh"} {
		a.call(token, http.MethodPut, "/enrollments/"+lang, `{}`, http.StatusOK, "", nil)
	}
	a.call(token, http.MethodPost, "/enrollments/en/open", "", http.StatusNoContent, "", nil)
	a.call(token, http.MethodPost, "/enrollments/zh/open", "", http.StatusNoContent, "", nil)
	var all list
	a.call(token, http.MethodGet, "/enrollments", "", http.StatusOK, "", &all)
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
	a := newApp(t)
	an, binh := a.signUp("an@example.com"), a.signUp("binh@example.com")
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
		a.call(an, http.MethodPut, "/enrollments/"+tt.lang, tt.body, tt.status, tt.code, nil)
	}
	a.call("", http.MethodPut, "/enrollments/ja", `{}`, http.StatusUnauthorized, "SESSION_EXPIRED", nil)
	a.call(an, http.MethodPut, "/enrollments/ja", `{}`, http.StatusOK, "", nil)
	var others list
	a.call(binh, http.MethodGet, "/enrollments", "", http.StatusOK, "", &others)
	if len(others.Items) != 0 {
		t.Errorf("another account sees %+v", others)
	}
}

func TestContent_OnlyFirstLevelIsOpen(t *testing.T) {
	t.Parallel()
	a := newApp(t)
	token := a.signUp("an@example.com")
	var catalog struct {
		Items []struct {
			Lang   string
			Levels []struct {
				Code string
				Open bool
			}
		}
	}
	a.call(token, http.MethodGet, "/languages", "", http.StatusOK, "", &catalog)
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
