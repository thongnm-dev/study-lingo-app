// Package config đọc cấu hình từ biến môi trường.
package config

import (
	"errors"
	"fmt"
	"net"
	"strconv"

	"github.com/thongnm-dev/study-lingo-app/backend/internal/platform/mail"
)

// Config là cấu hình của một tiến trình LangLoop.
type Config struct {
	Env         string
	Port        int
	DatabaseURL string
	Mail        mail.Config
	// MediaDir là thư mục chứa bản thu đã nhập.
	MediaDir string
	// ShowDrafts cho người học thấy bài chưa duyệt. Không bật được ở production.
	ShowDrafts bool
}

// Load đọc cấu hình qua getenv. Thiếu hoặc sai thì trả lỗi ngay lúc khởi động.
func Load(getenv func(string) string) (Config, error) {
	cfg := Config{Env: getenv("APP_ENV"), Port: 4000, DatabaseURL: getenv("DATABASE_URL"), MediaDir: getenv("MEDIA_DIR")}
	switch cfg.Env {
	case "":
		cfg.Env = "local"
	case "local", "staging", "production":
	default:
		return Config{}, fmt.Errorf("unknown APP_ENV %q", cfg.Env)
	}
	if cfg.DatabaseURL == "" {
		if cfg.Env != "local" {
			return Config{}, fmt.Errorf("DATABASE_URL is required when APP_ENV is %s", cfg.Env)
		}
		cfg.DatabaseURL = "postgres://langloop:langloop@localhost:5432/langloop?sslmode=disable"
	}
	if raw := getenv("PORT"); raw != "" {
		port, err := strconv.ParseUint(raw, 10, 16)
		if err != nil {
			return Config{}, fmt.Errorf("invalid PORT %q", raw)
		}
		cfg.Port = int(port)
	}
	if cfg.MediaDir == "" {
		if cfg.Env != "local" {
			return Config{}, fmt.Errorf("MEDIA_DIR is required when APP_ENV is %s", cfg.Env)
		}
		cfg.MediaDir = "media"
	}
	if raw := getenv("SHOW_DRAFTS"); raw != "" {
		show, err := strconv.ParseBool(raw)
		if err != nil {
			return Config{}, fmt.Errorf("invalid SHOW_DRAFTS %q", raw)
		}
		if show && cfg.Env == "production" {
			return Config{}, errors.New("SHOW_DRAFTS is not allowed when APP_ENV is production")
		}
		cfg.ShowDrafts = show
	}
	mailConfig, err := loadMail(getenv, cfg.Env)
	if err != nil {
		return Config{}, err
	}
	cfg.Mail = mailConfig
	return cfg, nil
}

// loadMail đọc máy chủ gửi email. Máy cá nhân dùng Mailpit trong deploy/compose.yaml.
func loadMail(getenv func(string) string, env string) (mail.Config, error) {
	addr, from := getenv("SMTP_ADDR"), getenv("MAIL_FROM")
	cfg := mail.Config{Username: getenv("SMTP_USERNAME"), Password: getenv("SMTP_PASSWORD"), From: from}
	if env == "local" {
		if addr == "" {
			addr = "localhost:1025"
		}
		if from == "" {
			cfg.From = "LangLoop <no-reply@langloop.localhost>"
		}
	} else if addr == "" || from == "" || cfg.Username == "" || cfg.Password == "" {
		return mail.Config{}, fmt.Errorf("SMTP_ADDR, SMTP_USERNAME, SMTP_PASSWORD and MAIL_FROM are required when APP_ENV is %s", env)
	}
	host, rawPort, err := net.SplitHostPort(addr)
	if err != nil {
		return mail.Config{}, fmt.Errorf("invalid SMTP_ADDR: %w", err)
	}
	port, err := strconv.ParseUint(rawPort, 10, 16)
	if err != nil {
		return mail.Config{}, fmt.Errorf("invalid SMTP_ADDR port %q", rawPort)
	}
	cfg.Host, cfg.Port = host, int(port)
	return cfg, nil
}
