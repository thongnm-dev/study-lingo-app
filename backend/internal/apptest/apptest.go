// Package apptest dựng API đủ module trên cơ sở dữ liệu riêng để kiểm thử qua HTTP.
package apptest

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
	"github.com/thongnm-dev/study-lingo-app/backend/internal/modules/langen"
	"github.com/thongnm-dev/study-lingo-app/backend/internal/modules/langja"
	"github.com/thongnm-dev/study-lingo-app/backend/internal/modules/langzh"
	"github.com/thongnm-dev/study-lingo-app/backend/internal/modules/learning"
	"github.com/thongnm-dev/study-lingo-app/backend/internal/platform/database/dbtest"
	"github.com/thongnm-dev/study-lingo-app/backend/internal/platform/queue"
	"github.com/thongnm-dev/study-lingo-app/backend/internal/server"
)

// App là API đang chạy trong một kiểm thử.
type App struct {
	t       *testing.T
	http    *echo.Echo
	Pool    *pgxpool.Pool
	Catalog *content.Module
}

// New dựng API.
func New(t *testing.T, opts content.Options) *App {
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
	catalog := content.New(pool, opts, accounts.SignedIn())
	study := learning.New(pool, catalog, accounts.SignedIn())
	english := langen.New(pool, catalog, study, accounts.SignedIn())
	japanese, err := langja.New(pool, catalog, study, accounts.SignedIn())
	if err != nil {
		t.Fatal(err)
	}
	chinese := langzh.New(pool, catalog, study, accounts.SignedIn())
	routes := []func(*echo.Echo){accounts.Routes, catalog.Routes, study.Routes, english.Routes, japanese.Routes, chinese.Routes}
	return &App{t: t, Pool: pool, Catalog: catalog, http: server.New(pool, zerolog.Nop(), routes...)}
}

// Call gửi yêu cầu, kiểm tra mã HTTP và mã lỗi, rồi đọc JSON vào out nếu out khác nil.
func (a *App) Call(token, method, path, body string, status int, code string, out any) {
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

// SignUp tạo tài khoản và trả token của phiên.
func (a *App) SignUp(email string) string {
	a.t.Helper()
	var res struct{ VerificationToken, Token string }
	a.Call("", http.MethodPost, "/auth/register",
		`{"email":"`+email+`","password":"mat-khau-1","ageConfirmed":true,"acceptTerms":true}`, http.StatusAccepted, "", &res)
	var body string
	if err := a.Pool.QueryRow(context.Background(),
		`SELECT args->>'body' FROM queue.river_job WHERE args->>'to' = $1 ORDER BY id DESC LIMIT 1`, email).Scan(&body); err != nil {
		a.t.Fatal(err)
	}
	a.Call("", http.MethodPost, "/auth/verify-email",
		`{"verificationToken":"`+res.VerificationToken+`","code":"`+sixDigits.FindString(body)+`","platform":"ios"}`, http.StatusCreated, "", &res)
	return res.Token
}
