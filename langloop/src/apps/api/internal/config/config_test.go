package config_test

import (
	"testing"

	"github.com/thongnm-dev/study-lingo-app/langloop/src/apps/api/internal/config"
)

func TestLoad(t *testing.T) {
	const db = "postgres://db"
	tests := []struct {
		name    string
		env     map[string]string
		want    config.Config
		wantErr bool
	}{
		{name: "mặc định cho máy cá nhân", want: config.Config{Env: "local", Port: 4000, DatabaseURL: "postgres://langloop:langloop@localhost:5432/langloop?sslmode=disable"}},
		{name: "đủ biến", env: map[string]string{"APP_ENV": "production", "DATABASE_URL": db, "PORT": "80"}, want: config.Config{Env: "production", Port: 80, DatabaseURL: db}},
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
