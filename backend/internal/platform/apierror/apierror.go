// Package apierror mô tả lỗi mà API được phép trả cho thiết bị.
package apierror

import "time"

// Error là lỗi có mã và lời nhắn hiện được cho người dùng.
type Error struct {
	Status     int
	Code       string
	Message    string
	Details    map[string]any
	RetryAfter time.Duration
}

func (e *Error) Error() string { return e.Code }
