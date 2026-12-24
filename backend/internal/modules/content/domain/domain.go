// Package domain chứa kiểu dữ liệu của module content.
package domain

import "github.com/google/uuid"

// Language là một ngôn ngữ học cùng các cấp, từ thấp tới cao.
type Language struct {
	Code   string
	NameVi string
	Levels []Level
}

// Level là một cấp học. Open cho biết người học đã chọn được cấp này.
type Level struct {
	ID   uuid.UUID
	Code string
	Open bool
}
