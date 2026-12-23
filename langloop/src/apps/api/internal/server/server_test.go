package server_test

import (
	"context"
	"errors"
	"net/http"
	"net/http/httptest"
	"strings"
	"testing"

	"github.com/rs/zerolog"

	"github.com/thongnm-dev/study-lingo-app/langloop/src/apps/api/internal/server"
)

type stubDB struct{ err error }

func (s stubDB) Ping(context.Context) error { return s.err }

func TestServerRoutes(t *testing.T) {
	down := errors.New("dial tcp 10.0.0.1: refused")
	tests := []struct {
		name, path string
		db         error
		status     int
		body       string
	}{
		{"còn sống dù mất cơ sở dữ liệu", "/health/live", down, http.StatusOK, `"status":"ok"`},
		{"sẵn sàng", "/health/ready", nil, http.StatusOK, `"status":"ok"`},
		{"chưa sẵn sàng", "/health/ready", down, http.StatusServiceUnavailable, `"code":"UNAVAILABLE"`},
		{"đường dẫn lạ", "/khong-co", nil, http.StatusNotFound, `"code":"NOT_FOUND"`},
	}
	for _, tt := range tests {
		t.Run(tt.name, func(t *testing.T) {
			rec := httptest.NewRecorder()
			server.New(stubDB{tt.db}, zerolog.Nop()).ServeHTTP(rec, httptest.NewRequest(http.MethodGet, tt.path, nil))
			if rec.Code != tt.status || !strings.Contains(rec.Body.String(), tt.body) {
				t.Errorf("got %d %s", rec.Code, rec.Body)
			}
			if strings.Contains(rec.Body.String(), "10.0.0.1") {
				t.Error("response leaks internal error")
			}
		})
	}
}
