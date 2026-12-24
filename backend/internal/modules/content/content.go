// Package content quản lý danh mục ngôn ngữ, bài học, mục học và câu hỏi.
package content

import (
	"context"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgxpool"
	"github.com/labstack/echo/v4"

	"github.com/thongnm-dev/study-lingo-app/backend/internal/lessonfile"
	"github.com/thongnm-dev/study-lingo-app/backend/internal/modules/content/domain"
	"github.com/thongnm-dev/study-lingo-app/backend/internal/modules/content/service"
	"github.com/thongnm-dev/study-lingo-app/backend/internal/modules/content/transport"
)

type (
	// Language là một ngôn ngữ học cùng các cấp.
	Language = domain.Language
	// Unit là một nhóm bài, một bài hoặc một bước trên lộ trình.
	Unit = domain.Unit
	// Item là một mục học của bài.
	Item = domain.Item
	// Example là một câu ví dụ.
	Example = domain.Example
	// Mistake là một lỗi hay gặp của mẫu câu.
	Mistake = domain.Mistake
	// Question là một câu trong bài.
	Question = domain.Question
	// Asset là một tệp đã chép vào kho.
	Asset = domain.Asset
	// Writer ghi một tệp bài học trong giao dịch của người gọi.
	Writer = service.Writer
	// UnitInput là phần riêng của một bài khi ghi.
	UnitInput = service.UnitInput
	// ExampleInput là một câu ví dụ khi ghi.
	ExampleInput = service.ExampleInput
)

const (
	// Published là trạng thái của nội dung đã được duyệt.
	Published = domain.Published
	// PassRatio là tỉ lệ đúng cần đạt ở phần kiểm tra cuối bài.
	PassRatio = domain.PassRatio
)

// Module là module content đã nối các lớp.
type Module struct {
	*service.Service
	mediaDir string
	signedIn []echo.MiddlewareFunc
}

// Options là cấu hình của module.
type Options struct {
	// ShowDrafts cho người học thấy bài chưa duyệt. Chỉ dùng khi chạy thử.
	ShowDrafts bool
	// MediaDir là thư mục chứa bản thu đã nhập.
	MediaDir string
}

// New nối các lớp của module. signedIn bảo vệ đường dẫn cần đăng nhập.
func New(pool *pgxpool.Pool, opts Options, signedIn []echo.MiddlewareFunc) *Module {
	return &Module{Service: service.New(pool, opts.ShowDrafts), mediaDir: opts.MediaDir, signedIn: signedIn}
}

// Routes khai báo đường dẫn của module.
func (m *Module) Routes(e *echo.Echo) {
	h := transport.New(m.Service, m.mediaDir)
	e.GET("/v1/languages", h.Languages, m.signedIn...)
	// Bản thu không chứa dữ liệu cá nhân, nên không cần đăng nhập và được phép lưu đệm.
	e.GET("/v1/media/:key", h.Media)
}

// NewWriter chuẩn bị ghi một tệp bài học.
func NewWriter(ctx context.Context, tx pgx.Tx, header lessonfile.Header, level uuid.UUID, files map[string]Asset) (*Writer, error) {
	return service.NewWriter(ctx, tx, header, level, files)
}

// Mistakes đổi các lỗi hay gặp trong tệp sang dạng để lưu.
func Mistakes(list []lessonfile.Mistake) []Mistake {
	out := make([]Mistake, len(list))
	for i, m := range list {
		out[i] = Mistake{Wrong: m.Wrong, Right: m.Right, WhyVi: m.WhyVI}
	}
	return out
}

// Examples đổi câu ví dụ tiếng Anh hoặc tiếng Nhật sang dạng để ghi.
func Examples(list []lessonfile.Example) []ExampleInput { return service.Examples(list) }

// MediaTypes là các định dạng âm thanh được nhận, theo đuôi tệp.
var MediaTypes = transport.MediaTypes
