package transport

import (
	"encoding/json"
	"errors"
	"net/http"
	"time"

	"github.com/google/uuid"
	"github.com/labstack/echo/v4"

	"github.com/thongnm-dev/study-lingo-app/backend/internal/modules/content"
	"github.com/thongnm-dev/study-lingo-app/backend/internal/modules/identity"
	"github.com/thongnm-dev/study-lingo-app/backend/internal/modules/learning/domain"
	"github.com/thongnm-dev/study-lingo-app/backend/internal/platform/apierror"
)

// maxActiveSeconds chặn số vô lý khi app chạy nền cả ngày.
const maxActiveSeconds = 4 * 60 * 60

// RefView là một bài được nhắc tới.
type RefView struct {
	ID      uuid.UUID `json:"id"`
	TitleVi string    `json:"titleVi"`
}

func refs(list []domain.Ref) []RefView {
	out := make([]RefView, len(list))
	for i, r := range list {
		out[i] = RefView(r)
	}
	return out
}

// UnitView là phần chung của một bài trên lộ trình ở cả ba ngôn ngữ.
type UnitView struct {
	ID       uuid.UUID    `json:"id"`
	TitleVi  string       `json:"titleVi"`
	IntroVi  string       `json:"introVi"`
	Minutes  int16        `json:"minutes"`
	Draft    bool         `json:"draft"`
	State    domain.State `json:"state"`
	Requires []RefView    `json:"requires"`
}

// NewUnitView tạo UnitView. Requires chỉ gồm các bài còn thiếu.
func NewUnitView(u domain.UnitState) UnitView {
	return UnitView{
		ID: u.ID, TitleVi: u.TitleVi, IntroVi: u.IntroVi, Minutes: u.Minutes, Draft: u.Draft(), State: u.State, Requires: refs(u.Missing),
	}
}

// ProgressView là số bài đã xong.
type ProgressView struct {
	Done  int `json:"done"`
	Total int `json:"total"`
}

// NewProgressView đếm số bài đã xong trong danh sách.
func NewProgressView(p domain.Path, ids []uuid.UUID) ProgressView {
	done, total := p.Progress(ids)
	return ProgressView{Done: done, Total: total}
}

// GroupView là phần chung của một chương, chặng hoặc bài khóa trên lộ trình.
type GroupView struct {
	ID       uuid.UUID    `json:"id"`
	TitleVi  string       `json:"titleVi"`
	IntroVi  string       `json:"introVi"`
	Draft    bool         `json:"draft"`
	Progress ProgressView `json:"progress"`
}

// NewGroupView tạo GroupView. ids là các bài trong nhóm.
func NewGroupView(p domain.Path, group domain.UnitState, ids []uuid.UUID) GroupView {
	return GroupView{ID: group.ID, TitleVi: group.TitleVi, IntroVi: group.IntroVi, Draft: group.Draft(), Progress: NewProgressView(p, ids)}
}

// QuestionView là một câu hỏi kèm đáp án, để thiết bị phản hồi ngay cả khi mạng chậm.
type QuestionView struct {
	ID        uuid.UUID       `json:"id"`
	Stage     string          `json:"stage"`
	Skill     string          `json:"skill"`
	Type      string          `json:"type"`
	Prompt    json.RawMessage `json:"prompt"`
	Answer    json.RawMessage `json:"answer"`
	ExplainVi string          `json:"explainVi"`
}

// NewQuestionViews đổi các câu hỏi sang dạng trả cho thiết bị.
func NewQuestionViews(list []content.Question) []QuestionView {
	views := make([]QuestionView, len(list))
	for i, q := range list {
		views[i] = QuestionView{ID: q.ID, Stage: q.Stage, Skill: q.Skill, Type: q.Type, Prompt: q.Prompt, Answer: q.Answer, ExplainVi: q.ExplainVi}
	}
	return views
}

// LessonView là phần chung của một bài khi mở để học.
type LessonView struct {
	UnitView
	PassRatio  float64         `json:"passRatio"`
	Questions  []QuestionView  `json:"questions"`
	Position   json.RawMessage `json:"position"`
	SavedAt    *time.Time      `json:"savedAt"`
	FinishedAt *time.Time      `json:"finishedAt"`
}

// NewLessonView tạo LessonView.
func NewLessonView(l domain.Lesson) LessonView {
	return LessonView{
		UnitView: NewUnitView(l.UnitState), PassRatio: l.PassRatio, Questions: NewQuestionViews(l.Questions),
		Position: l.Position, SavedAt: l.SavedAt, FinishedAt: l.FinishedAt,
	}
}

// UnitID đọc mã bài trên đường dẫn.
func UnitID(c echo.Context) (uuid.UUID, error) {
	id, err := uuid.Parse(c.Param("id"))
	if err != nil {
		return id, echo.ErrNotFound
	}
	return id, nil
}

type positionRequest struct {
	Position json.RawMessage `json:"position"`
	SavedAt  time.Time       `json:"savedAt"`
}

func (h *Handler) savePosition(lang string) echo.HandlerFunc {
	return func(c echo.Context) error {
		id, err := UnitID(c)
		if err != nil {
			return err
		}
		var req positionRequest
		if err := c.Bind(&req); err != nil {
			return err
		}
		if len(req.Position) == 0 || req.Position[0] != '{' || req.SavedAt.IsZero() {
			return invalid(map[string]any{"position": "Vị trí học không hợp lệ."})
		}
		// Đồng hồ chạy nhanh không được chặn các lần lưu sau.
		if now := time.Now(); req.SavedAt.After(now) {
			req.SavedAt = now
		}
		if err := h.svc.SavePosition(c.Request().Context(), identity.UserID(c), lang, id, req.Position, req.SavedAt); err != nil {
			return PublicError(err)
		}
		return c.NoContent(http.StatusNoContent)
	}
}

type attemptRequest struct {
	ID            uuid.UUID `json:"id"`
	UnitID        uuid.UUID `json:"unitId"`
	StartedAt     time.Time `json:"startedAt"`
	CompletedAt   time.Time `json:"completedAt"`
	ActiveSeconds int32     `json:"activeSeconds"`
	Answers       []struct {
		QuestionVersionID uuid.UUID       `json:"questionVersionId"`
		Answer            json.RawMessage `json:"answer"`
		AnsweredAt        time.Time       `json:"answeredAt"`
	} `json:"answers"`
}

type attemptResponse struct {
	Status          string      `json:"status"`
	Correct         int         `json:"correct"`
	Total           int         `json:"total"`
	UnlockedUnitIDs []uuid.UUID `json:"unlockedUnitIds"`
}

func (h *Handler) submit(lang string) echo.HandlerFunc {
	return func(c echo.Context) error {
		var req attemptRequest
		if err := c.Bind(&req); err != nil {
			return err
		}
		if req.ID == uuid.Nil || req.UnitID == uuid.Nil || req.StartedAt.IsZero() || req.CompletedAt.IsZero() || req.ActiveSeconds < 0 {
			return invalid(map[string]any{"attempt": "Lượt học không hợp lệ."})
		}
		attempt := domain.Attempt{
			ID: req.ID, UnitID: req.UnitID, StartedAt: req.StartedAt.UTC(), CompletedAt: req.CompletedAt.UTC(),
			ActiveSeconds: min(req.ActiveSeconds, maxActiveSeconds), Answers: make([]domain.Answer, len(req.Answers)),
		}
		for i, a := range req.Answers {
			if len(a.Answer) == 0 || a.Answer[0] != '{' {
				return PublicError(domain.ErrBadAnswer)
			}
			attempt.Answers[i] = domain.Answer{VersionID: a.QuestionVersionID, Answer: a.Answer, AnsweredAt: a.AnsweredAt.UTC()}
		}
		result, err := h.svc.Submit(c.Request().Context(), identity.UserID(c), identity.Timezone(c), lang, attempt)
		if err != nil {
			return PublicError(err)
		}
		response := attemptResponse{Status: "not_passed", Correct: result.Correct, Total: result.Total, UnlockedUnitIDs: []uuid.UUID{}}
		if result.Passed {
			response.Status = "completed"
			response.UnlockedUnitIDs = append(response.UnlockedUnitIDs, result.Unlocked...)
		}
		return c.JSON(http.StatusOK, response)
	}
}

// PublicError đổi lỗi nghiệp vụ thành lỗi mà API trả cho thiết bị. Các module ngôn ngữ dùng chung.
func PublicError(err error) error {
	var locked *domain.LockedError
	switch {
	case errors.Is(err, domain.ErrUnknownLanguage), errors.Is(err, domain.ErrNotFound):
		return echo.ErrNotFound
	case errors.Is(err, domain.ErrLevelClosed):
		return invalid(map[string]any{"level": "Cấp này chưa mở."})
	case errors.Is(err, domain.ErrNotEnrolled):
		return &apierror.Error{Status: http.StatusForbidden, Code: "NOT_ENROLLED", Message: "Bạn chưa thêm ngôn ngữ này."}
	case errors.As(err, &locked):
		return &apierror.Error{
			Status: http.StatusConflict, Code: "UNIT_LOCKED", Message: "Bạn cần học xong bài trước.",
			Details: map[string]any{"requires": refs(locked.Missing)},
		}
	case errors.Is(err, domain.ErrAttemptConflict):
		return &apierror.Error{Status: http.StatusConflict, Code: "ATTEMPT_CONFLICT", Message: "Lượt học này đã được ghi với nội dung khác."}
	case errors.Is(err, domain.ErrBadReview):
		return invalid(map[string]any{"reviews": "Kết quả ôn không hợp lệ."})
	case errors.Is(err, domain.ErrBadHandwriting):
		return invalid(map[string]any{"handwriting": "Kết quả viết không hợp lệ."})
	case errors.Is(err, domain.ErrBadAnswer):
		return invalid(map[string]any{"answers": "Câu trả lời không hợp lệ."})
	}
	return err
}
