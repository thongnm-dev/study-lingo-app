// Package learning quản lý ngôn ngữ đang học, trạng thái bài, chấm bài và tiến độ.
package learning

import (
	"github.com/google/uuid"
	"github.com/jackc/pgx/v5/pgxpool"
	"github.com/labstack/echo/v4"

	"github.com/thongnm-dev/study-lingo-app/backend/internal/modules/content"
	"github.com/thongnm-dev/study-lingo-app/backend/internal/modules/learning/domain"
	"github.com/thongnm-dev/study-lingo-app/backend/internal/modules/learning/service"
	"github.com/thongnm-dev/study-lingo-app/backend/internal/modules/learning/transport"
)

type (
	// Path là mọi bài ở cấp đang học của một người, kèm trạng thái.
	Path = domain.Path
	// UnitState là một bài kèm trạng thái.
	UnitState = domain.UnitState
	// Lesson là một bài đang mở để học.
	Lesson = domain.Lesson
	// UnitView là phần chung của một bài trên lộ trình trong phản hồi API.
	UnitView = transport.UnitView
	// GroupView là phần chung của một chương, chặng hoặc bài khóa trong phản hồi API.
	GroupView = transport.GroupView
	// ProgressView là số bài đã xong trong phản hồi API.
	ProgressView = transport.ProgressView
	// LessonView là phần chung của một bài đang mở trong phản hồi API.
	LessonView = transport.LessonView
	// QuestionView là một câu hỏi trong phản hồi API.
	QuestionView = transport.QuestionView
	// Card là thẻ ôn của một mục học.
	Card = domain.Card
	// ReviewPlan là các thẻ cần ôn hôm nay.
	ReviewPlan = domain.ReviewPlan
	// ScriptCards là thẻ đọc và thẻ viết của một chữ.
	ScriptCards = domain.ScriptCards
	// ScriptCardsView là trạng thái ôn đọc và viết của một chữ trong phản hồi API.
	ScriptCardsView = transport.ScriptCardsView
	// Attempt là một lượt làm bài do thiết bị gửi.
	Attempt = domain.Attempt
	// Answer là một câu trả lời trong lượt.
	Answer = domain.Answer
	// Waiver là kết quả kiểm tra để bỏ qua các bài đã biết.
	Waiver = domain.Waiver
	// CardView là trạng thái ôn của một mục học trong phản hồi API.
	CardView = transport.CardView
	// DueView là phần chung của một thẻ tới hạn trong phản hồi API.
	DueView = transport.DueView
)

// ReadCard là loại thẻ ôn đọc chữ.
const ReadCard = domain.ReadCard

var (
	// ErrNotFound là bài không có, chưa phát hành hoặc thuộc cấp khác.
	ErrNotFound = domain.ErrNotFound
	// ErrBadAnswer là câu trả lời sai định dạng.
	ErrBadAnswer = domain.ErrBadAnswer
)

// NewUnitView tạo UnitView.
func NewUnitView(u UnitState) UnitView { return transport.NewUnitView(u) }

// NewProgressView đếm số bài đã xong trong danh sách.
func NewProgressView(p Path, ids []uuid.UUID) ProgressView { return transport.NewProgressView(p, ids) }

// NewGroupView tạo GroupView. ids là các bài trong nhóm.
func NewGroupView(p Path, group UnitState, ids []uuid.UUID) GroupView {
	return transport.NewGroupView(p, group, ids)
}

// UnitID đọc mã bài trên đường dẫn.
func UnitID(c echo.Context) (uuid.UUID, error) { return transport.UnitID(c) }

// NewLessonView tạo LessonView.
func NewLessonView(l Lesson) LessonView { return transport.NewLessonView(l) }

// NewQuestionViews đổi các câu hỏi sang dạng trả cho thiết bị.
func NewQuestionViews(list []content.Question) []QuestionView {
	return transport.NewQuestionViews(list)
}

// NewCardView trả trạng thái ôn của một mục, hoặc nil nếu mục chưa vào lịch ôn.
func NewCardView(cards map[uuid.UUID]Card, item uuid.UUID) *CardView {
	return transport.NewCardView(cards, item)
}

// NewScriptCardsView tạo ScriptCardsView.
func NewScriptCardsView(cards ScriptCards) ScriptCardsView {
	return transport.NewScriptCardsView(cards)
}

// NewDueView tạo DueView.
func NewDueView(c domain.DueCard) DueView { return transport.NewDueView(c) }

// SearchKey gộp các cách gọi của một mục thành chuỗi để thiết bị tìm không phân biệt hoa thường và dấu.
func SearchKey(parts ...string) string { return domain.SearchKey(parts...) }

// ShareHan cho biết hai từ có chung một chữ Hán.
func ShareHan(a, b string) bool { return domain.ShareHan(a, b) }

// PublicError đổi lỗi nghiệp vụ thành lỗi mà API trả cho thiết bị.
func PublicError(err error) error { return transport.PublicError(err) }

// Module là module learning đã nối các lớp.
type Module struct {
	*service.Service
	handler  *transport.Handler
	signedIn []echo.MiddlewareFunc
}

// New nối các lớp của module. signedIn bảo vệ đường dẫn cần đăng nhập.
func New(pool *pgxpool.Pool, catalog service.Catalog, signedIn []echo.MiddlewareFunc) *Module {
	svc := service.New(pool, catalog)
	return &Module{Service: svc, handler: transport.New(svc), signedIn: signedIn}
}

// Routes khai báo đường dẫn của module.
func (m *Module) Routes(e *echo.Echo) { m.handler.Routes(e, m.signedIn) }
