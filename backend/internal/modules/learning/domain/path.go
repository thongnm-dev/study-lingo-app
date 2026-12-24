package domain

import (
	"encoding/json"
	"strings"
	"time"

	"github.com/google/uuid"

	"github.com/thongnm-dev/study-lingo-app/backend/internal/modules/content"
)

// State là trạng thái của một bài với một người học.
type State string

// Các trạng thái của bài.
const (
	Locked     State = "locked"
	Open       State = "open"
	InProgress State = "in_progress"
	Completed  State = "completed"
)

// Ref chỉ tới một bài.
type Ref struct {
	ID      uuid.UUID
	TitleVi string
}

// UnitState là một bài kèm trạng thái.
type UnitState struct {
	content.Unit
	State State
	// Missing là các bài phải học xong để mở khóa bài này.
	Missing []Ref
	// StudiedAt là lần học gần nhất.
	StudiedAt time.Time
}

// Path là mọi bài ở cấp đang học của một người.
type Path struct {
	Level string
	Units map[uuid.UUID]UnitState
}

// Progress đếm số bài đã xong trong danh sách.
func (p Path) Progress(ids []uuid.UUID) (done, total int) {
	for _, id := range ids {
		if p.Units[id].State == Completed {
			done++
		}
	}
	return done, len(ids)
}

// Next chọn bài để học tiếp: bài đang dở gần nhất, nếu không có thì bài mở đầu tiên theo thứ tự.
func (p Path) Next(ids []uuid.UUID) (UnitState, bool) {
	var next UnitState
	found := false
	for _, id := range ids {
		u := p.Units[id]
		switch {
		case u.State == InProgress && (next.State != InProgress || u.StudiedAt.After(next.StudiedAt)):
			next, found = u, true
		case u.State == Open && !found:
			next, found = u, true
		}
	}
	return next, found
}

// LockedError là lỗi khi mở bài còn khóa.
type LockedError struct{ Missing []Ref }

func (e *LockedError) Error() string {
	titles := make([]string, len(e.Missing))
	for i, m := range e.Missing {
		titles[i] = m.TitleVi
	}
	return "unit is locked by " + strings.Join(titles, ", ")
}

// Lesson là một bài đang mở để học.
type Lesson struct {
	UnitState
	Questions []content.Question
	// Position là chỗ đang học dở, do thiết bị tự định dạng.
	Position json.RawMessage
	SavedAt  *time.Time
	// FinishedAt là lúc kết thúc lượt gần nhất.
	FinishedAt *time.Time
}

// Attempt là một lượt học đã làm xong trên thiết bị.
type Attempt struct {
	ID            uuid.UUID
	UnitID        uuid.UUID
	StartedAt     time.Time
	CompletedAt   time.Time
	ActiveSeconds int32
	Answers       []Answer
}

// Answer là câu trả lời cuối cùng cho một câu hỏi.
type Answer struct {
	// VersionID là bản câu hỏi người học đã thấy.
	VersionID  uuid.UUID
	Answer     json.RawMessage
	AnsweredAt time.Time
}

// Result là kết quả của một lượt học.
type Result struct {
	Passed   bool
	Correct  int
	Total    int
	Unlocked []uuid.UUID
}

// Ratio là tỉ lệ đúng. Bài chỉ có câu tự đánh giá được tính là trọn vẹn.
func (r Result) Ratio() float64 {
	if r.Total == 0 {
		return 1
	}
	return float64(r.Correct) / float64(r.Total)
}
