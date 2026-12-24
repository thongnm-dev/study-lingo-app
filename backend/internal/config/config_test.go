package config_test

import (
	"testing"

	"github.com/thongnm-dev/study-lingo-app/backend/internal/config"
	"github.com/thongnm-dev/study-lingo-app/backend/internal/platform/mail"
)

func TestLoad(t *testing.T) {
	const db = "postgres://db"
	tests := []struct {
		name    string
		env     map[string]string
		want    config.Config
		wantErr bool
	}{
		{name: "mặc định cho máy cá nhân", want: config.Config{Env: "local", Port: 4000, DatabaseURL: "postgres://langloop:langloop@localhost:5432/langloop?sslmode=disable",
			MediaDir: "media", Mail: mail.Config{Host: "localhost", Port: 1025, From: "LangLoop <no-reply@langloop.localhost>"}}},
		{name: "đủ biến", env: map[string]string{"APP_ENV": "production", "DATABASE_URL": db, "PORT": "80", "SMTP_ADDR": "smtp:587", "SMTP_USERNAME": "u", "SMTP_PASSWORD": "p", "MAIL_FROM": "a@b.vn", "MEDIA_DIR": "/media"},
			want: config.Config{Env: "production", Port: 80, DatabaseURL: db, MediaDir: "/media", Mail: mail.Config{Host: "smtp", Port: 587, Username: "u", Password: "p", From: "a@b.vn"}}},
		{name: "thiếu máy chủ gửi email", env: map[string]string{"APP_ENV": "production", "DATABASE_URL": db, "MEDIA_DIR": "/media"}, wantErr: true},
		{name: "thiếu kho bản thu", env: map[string]string{"APP_ENV": "staging", "DATABASE_URL": db}, wantErr: true},
		{name: "bản nháp ở production", env: map[string]string{"APP_ENV": "production", "DATABASE_URL": db, "MEDIA_DIR": "/media", "SHOW_DRAFTS": "true"}, wantErr: true},
		{name: "SHOW_DRAFTS sai", env: map[string]string{"SHOW_DRAFTS": "có"}, wantErr: true},
		{name: "địa chỉ gửi email sai", env: map[string]string{"SMTP_ADDR": "localhost"}, wantErr: true},
		{name: "thiếu cơ sở dữ liệu", env: map[string]string{"APP_ENV": "production"}, wantErr: true},
		{name: "môi trường lạ", env: map[string]string{"APP_ENV": "khac"}, wantErr: true},
		{name: "cổng sai", env: map[string]string{"PORT": "70000"}, wantErr: true},
	}
	for _, tt := range tests {
		t.Run(tt.name, func(t *testing.T) {
			got, err := config.Load(func(k string) string { return tt.env[k] })
			if (err != nil) != tt.wantErr {
				t.Fatalf("err = %v, wantErr %v", err, tt.wantErr)
			}
			if got != tt.want {
				t.Errorf("got %+v, want %+v", got, tt.want)
			}
		})
	}
}
