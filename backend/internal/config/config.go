// Package config đọc cấu hình từ biến môi trường.
package config

import (
	"fmt"
	"strconv"
)

// Config là cấu hình của một tiến trình LangLoop.
type Config struct {
	Env         string
	Port        int
	DatabaseURL string
}

// Load đọc cấu hình qua getenv. Thiếu hoặc sai thì trả lỗi ngay lúc khởi động.
func Load(getenv func(string) string) (Config, error) {
	cfg := Config{Env: getenv("APP_ENV"), Port: 4000, DatabaseURL: getenv("DATABASE_URL")}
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
	return cfg, nil
}
