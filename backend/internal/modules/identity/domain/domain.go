// Package domain chứa kiểu dữ liệu và lỗi của module identity.
package domain

import (
	"errors"
	"time"

	"github.com/google/uuid"
)

// User là người đang đăng nhập.
type User struct {
	ID          uuid.UUID
	Email       string
	DisplayName string
}

// Session là phiên vừa tạo. Token chỉ có ở đây, cơ sở dữ liệu lưu bản băm.
type Session struct {
	Token     string
	ExpiresAt time.Time
	User      User
}

// Platform là nơi người dùng đăng nhập.
type Platform string

// Các nền tảng được hỗ trợ.
const (
	Web     Platform = "web"
	IOS     Platform = "ios"
	Android Platform = "android"
)

var (
	// ErrInvalidCredentials không cho biết email có tồn tại hay không.
	ErrInvalidCredentials = errors.New("invalid credentials")
	// ErrInvalidCode gộp mã sai, hết hạn, đã dùng và quá số lần thử.
	ErrInvalidCode = errors.New("invalid or expired code")
	// ErrNoSession là phiên không tồn tại, hết hạn hoặc đã bị thu hồi.
	ErrNoSession = errors.New("no active session")
)

// RateLimitedError báo người dùng thử quá nhiều lần.
type RateLimitedError struct{ RetryAfter time.Duration }

func (e *RateLimitedError) Error() string { return "rate limited" }
