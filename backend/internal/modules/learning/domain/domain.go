// Package domain chứa kiểu dữ liệu và lỗi của module learning.
package domain

import (
	"errors"
	"time"
)

// Enrollment là một ngôn ngữ người học đã thêm.
type Enrollment struct {
	Lang         string
	Level        string
	Reason       string
	DailyMinutes int16
	// KnowsKana chỉ dùng cho tiếng Nhật: người học muốn bỏ qua chặng Kana.
	KnowsKana    bool
	Hidden       bool
	LastOpenedAt *time.Time
}

// Change là phần cần đổi của một ngôn ngữ. Trường nil thì giữ nguyên.
type Change struct {
	Level        *string
	Reason       *string
	DailyMinutes *int16
	KnowsKana    *bool
	Hidden       *bool
}

var (
	// ErrUnknownLanguage là ngôn ngữ LangLoop không có.
	ErrUnknownLanguage = errors.New("unknown language")
	// ErrLevelClosed là cấp không có hoặc chưa mở.
	ErrLevelClosed = errors.New("level is not open")
	// ErrNotEnrolled là ngôn ngữ người học chưa thêm hoặc đã ẩn.
	ErrNotEnrolled = errors.New("not enrolled")
)
