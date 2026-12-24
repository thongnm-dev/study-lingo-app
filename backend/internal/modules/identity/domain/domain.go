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
	Timezone    string
	Settings    Settings
}

// Settings là cài đặt hiển thị, dùng chung cho mọi thiết bị của người dùng.
type Settings struct {
	Theme        string `json:"theme"`
	TextSize     string `json:"textSize"`
	ReduceMotion bool   `json:"reduceMotion"`
	// SoundEffects là tiếng báo đúng, sai trong bài. AutoplayAudio tự phát bản thu khi mở thẻ.
	SoundEffects  bool `json:"soundEffects"`
	AutoplayAudio bool `json:"autoplayAudio"`
}

// DefaultSettings là cài đặt của người chưa đổi gì.
func DefaultSettings() Settings {
	return Settings{Theme: "system", TextSize: "medium", SoundEffects: true, AutoplayAudio: true}
}

// ProfileChange là phần hồ sơ cần đổi. Trường nil thì giữ nguyên.
type ProfileChange struct {
	DisplayName   *string
	Timezone      *string
	Theme         *string
	TextSize      *string
	ReduceMotion  *bool
	SoundEffects  *bool
	AutoplayAudio *bool
}

// ActiveSession là phiên của yêu cầu hiện tại.
type ActiveSession struct {
	ID        uuid.UUID
	ExpiresAt time.Time
	// Renewed cho biết phiên vừa được gia hạn, nên cookie của Web cũng phải gia hạn theo.
	Renewed bool
	User    User
}

// Device là một thiết bị đang đăng nhập.
type Device struct {
	ID         uuid.UUID
	Platform   Platform
	CreatedAt  time.Time
	LastSeenAt time.Time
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
	// ErrWrongPassword là mật khẩu hiện tại nhập sai khi đổi mật khẩu.
	ErrWrongPassword = errors.New("wrong current password")
	// ErrNotFound là thiết bị không có hoặc không thuộc về người dùng.
	ErrNotFound = errors.New("not found")
)

// RateLimitedError báo người dùng thử quá nhiều lần.
type RateLimitedError struct{ RetryAfter time.Duration }

func (e *RateLimitedError) Error() string { return "rate limited" }
