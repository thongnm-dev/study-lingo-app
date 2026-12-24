// Package transport nhận yêu cầu HTTP của module tiếng Anh.
package transport

import (
	"net/http"

	"github.com/google/uuid"
	"github.com/labstack/echo/v4"

	"github.com/thongnm-dev/study-lingo-app/backend/internal/modules/identity"
	"github.com/thongnm-dev/study-lingo-app/backend/internal/modules/langen/service"
	"github.com/thongnm-dev/study-lingo-app/backend/internal/modules/learning"
)

// Handler phục vụ các đường dẫn tiếng Anh.
type Handler struct{ svc *service.Service }

// New tạo Handler.
func New(svc *service.Service) *Handler { return &Handler{svc: svc} }

type lessonView struct {
	learning.UnitView
	Type string `json:"type"`
}

type nextView struct {
	lessonView
	ChapterTitleVi string `json:"chapterTitleVi"`
}

type chapterView struct {
	learning.GroupView
	Lessons []lessonView `json:"lessons"`
}

type roadmapResponse struct {
	Level    string                `json:"level"`
	Progress learning.ProgressView `json:"progress"`
	Next     *nextView             `json:"next"`
	Chapters []chapterView         `json:"chapters"`
}

// newRoadmap dựng lộ trình, và mô tả từng bài theo mã bài để các màn khác dẫn tới.
func newRoadmap(path learning.Path, chapters []service.Chapter) (roadmapResponse, map[uuid.UUID]nextView) {
	response := roadmapResponse{Level: path.Level, Chapters: make([]chapterView, len(chapters))}
	var all []uuid.UUID
	views := map[uuid.UUID]nextView{}
	for i, chapter := range chapters {
		group := path.Units[chapter.ID]
		ids, lessons := make([]uuid.UUID, len(chapter.Lessons)), make([]lessonView, len(chapter.Lessons))
		for j, l := range chapter.Lessons {
			ids[j], lessons[j] = l.ID, lessonView{UnitView: learning.NewUnitView(path.Units[l.ID]), Type: l.Type}
			views[l.ID] = nextView{lessonView: lessons[j], ChapterTitleVi: group.TitleVi}
		}
		all = append(all, ids...)
		response.Chapters[i] = chapterView{GroupView: learning.NewGroupView(path, group, ids), Lessons: lessons}
	}
	response.Progress = learning.NewProgressView(path, all)
	if next, ok := path.Next(all); ok {
		view := views[next.ID]
		response.Next = &view
	}
	return response, views
}

// Roadmap trả lộ trình theo chương và bài nên học tiếp.
func (h *Handler) Roadmap(c echo.Context) error {
	path, chapters, err := h.svc.Roadmap(c.Request().Context(), identity.UserID(c))
	if err != nil {
		return learning.PublicError(err)
	}
	response, _ := newRoadmap(path, chapters)
	return c.JSON(http.StatusOK, response)
}

type lessonResponse struct {
	learning.LessonView
	service.Content
}

// Lesson trả nội dung một bài để học.
func (h *Handler) Lesson(c echo.Context) error {
	id, err := learning.UnitID(c)
	if err != nil {
		return err
	}
	lesson, content, err := h.svc.Lesson(c.Request().Context(), identity.UserID(c), id)
	if err != nil {
		return learning.PublicError(err)
	}
	return c.JSON(http.StatusOK, lessonResponse{LessonView: learning.NewLessonView(lesson), Content: content})
}
