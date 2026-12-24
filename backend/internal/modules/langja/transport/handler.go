// Package transport nhận yêu cầu HTTP của module tiếng Nhật.
package transport

import (
	"net/http"

	"github.com/google/uuid"
	"github.com/labstack/echo/v4"

	"github.com/thongnm-dev/study-lingo-app/backend/internal/modules/identity"
	"github.com/thongnm-dev/study-lingo-app/backend/internal/modules/langja/service"
	"github.com/thongnm-dev/study-lingo-app/backend/internal/modules/learning"
)

// Handler phục vụ các đường dẫn tiếng Nhật.
type Handler struct{ svc *service.Service }

// New tạo Handler.
func New(svc *service.Service) *Handler { return &Handler{svc: svc} }

type lessonView struct {
	learning.UnitView
	Track string `json:"track"`
}

type nextView struct {
	lessonView
	StageTitleVi string `json:"stageTitleVi"`
}

type stageView struct {
	learning.GroupView
	Kana    bool         `json:"kana"`
	Lessons []lessonView `json:"lessons"`
}

type roadmapResponse struct {
	Level    string                `json:"level"`
	Progress learning.ProgressView `json:"progress"`
	Next     *nextView             `json:"next"`
	Stages   []stageView           `json:"stages"`
}

// newRoadmap dựng lộ trình, và mô tả từng bài theo mã bài để các màn khác dẫn tới.
func newRoadmap(path learning.Path, stages []service.Stage) (roadmapResponse, map[uuid.UUID]nextView) {
	response := roadmapResponse{Level: path.Level, Stages: make([]stageView, len(stages))}
	var all []uuid.UUID
	views := map[uuid.UUID]nextView{}
	for i, stage := range stages {
		group := path.Units[stage.ID]
		ids, lessons := make([]uuid.UUID, len(stage.Lessons)), make([]lessonView, len(stage.Lessons))
		for j, l := range stage.Lessons {
			ids[j], lessons[j] = l.ID, lessonView{UnitView: learning.NewUnitView(path.Units[l.ID]), Track: l.Track}
			views[l.ID] = nextView{lessonView: lessons[j], StageTitleVi: group.TitleVi}
		}
		all = append(all, ids...)
		response.Stages[i] = stageView{GroupView: learning.NewGroupView(path, group, ids), Kana: stage.Kana, Lessons: lessons}
	}
	response.Progress = learning.NewProgressView(path, all)
	if next, ok := path.Next(all); ok {
		view := views[next.ID]
		response.Next = &view
	}
	return response, views
}

// Roadmap trả lộ trình theo chặng và bài nên học tiếp.
func (h *Handler) Roadmap(c echo.Context) error {
	path, stages, err := h.svc.Roadmap(c.Request().Context(), identity.UserID(c))
	if err != nil {
		return learning.PublicError(err)
	}
	response, _ := newRoadmap(path, stages)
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
