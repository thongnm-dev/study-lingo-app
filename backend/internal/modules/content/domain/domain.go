// Package domain chứa kiểu dữ liệu của module content.
package domain

import (
	"encoding/json"
	"errors"

	"github.com/google/uuid"
)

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

// Published là trạng thái của nội dung đã được duyệt.
const Published = "published"

// PassRatio là tỉ lệ đúng cần đạt ở phần kiểm tra cuối bài.
const PassRatio = 0.8

// Unit là một nhóm bài, một bài hoặc một bước trên lộ trình.
type Unit struct {
	ID        uuid.UUID
	Lang      string
	LevelID   uuid.UUID
	Kind      string
	Slug      string
	TitleVi   string
	IntroVi   string
	Minutes   int16
	PassRatio float64
	Status    string
	Author    string
	Reviewer  string
	// Requires là các bài phải học xong trước.
	Requires []uuid.UUID
}

// Draft cho biết bài chưa được duyệt.
func (u Unit) Draft() bool { return u.Status != Published }

// Item là một mục học của bài: từ, chữ hoặc mẫu câu. Phần riêng của từng ngôn ngữ nằm ở module ngôn ngữ.
type Item struct {
	ID uuid.UUID
	// UnitID là bài dạy mục này. Chỉ có khi đọc theo bài.
	UnitID   uuid.UUID
	Lang     string
	LevelID  uuid.UUID
	Kind     string
	Slug     string
	Label    string
	Status   string
	Examples []Example
}

// Example là một câu ví dụ. Audio rỗng nghĩa là chưa có bản thu.
type Example struct {
	Text   string `json:"text"`
	Pinyin string `json:"pinyin,omitempty"`
	Vi     string `json:"vi"`
	Audio  string `json:"audio"`
}

// Mistake là một lỗi hay gặp của mẫu câu.
type Mistake struct {
	Wrong string `json:"wrong"`
	Right string `json:"right"`
	WhyVi string `json:"whyVi"`
}

// Question là một câu trong bài. ID là mã của bản câu hỏi, đổi khi nội dung câu đổi.
type Question struct {
	ID         uuid.UUID
	QuestionID uuid.UUID
	Slug       string
	Stage      string
	Skill      string
	Type       string
	Prompt     json.RawMessage
	Answer     json.RawMessage
	ExplainVi  string
	Status     string
	// Current là bản đang dùng. Bản cũ chỉ còn để chấm lượt học dở.
	Current bool
	Items   []uuid.UUID
}

// Asset là một tệp đã chép vào kho.
type Asset struct {
	Key, Mime, Checksum, License string
}

var (
	// ErrPublished là lỗi khi nhập bản nháp đè lên bài đã phát hành.
	ErrPublished = errors.New("published content cannot be replaced by a draft")
	// ErrItemTaken là lỗi khi mục học đã thuộc về một bài khác.
	ErrItemTaken = errors.New("item belongs to another unit")
	// ErrNoGroup là lỗi khi chương hoặc chặng của bài chưa được nhập.
	ErrNoGroup = errors.New("chapter or stage is missing, import its outline first")
	// ErrGroupDraft là lỗi khi phát hành bài trong một nhóm còn là bản nháp.
	ErrGroupDraft = errors.New("chapter or stage is still a draft")
	// ErrCycle là lỗi khi điều kiện học tạo thành vòng.
	ErrCycle = errors.New("prerequisites form a cycle")
)
