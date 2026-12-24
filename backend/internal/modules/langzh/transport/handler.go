// Package transport nhận yêu cầu HTTP của module tiếng Trung.
package transport

import (
	"net/http"

	"github.com/google/uuid"
	"github.com/labstack/echo/v4"

	"github.com/thongnm-dev/study-lingo-app/backend/internal/modules/identity"
	"github.com/thongnm-dev/study-lingo-app/backend/internal/modules/langzh/service"
	"github.com/thongnm-dev/study-lingo-app/backend/internal/modules/learning"
)

// Handler phục vụ các đường dẫn tiếng Trung.
type Handler struct{ svc *service.Service }

// New tạo Handler.
func New(svc *service.Service) *Handler { return &Handler{svc: svc} }

type stepView struct {
	learning.UnitView
	Type string `json:"type"`
}

type textUnitView struct {
	learning.GroupView
	Minutes int16      `json:"minutes"`
	Steps   []stepView `json:"steps"`
}

type nextView struct {
	stepView
	TextUnitID      uuid.UUID `json:"textUnitId"`
	TextUnitTitleVi string    `json:"textUnitTitleVi"`
	// Number là thứ tự của bước trong bài khóa, từ 1.
	Number int `json:"number"`
}

type roadmapResponse struct {
	Level    string                `json:"level"`
	Progress learning.ProgressView `json:"progress"`
	Next     *nextView             `json:"next"`
	Units    []textUnitView        `json:"units"`
}

func newTextUnitView(path learning.Path, unit service.TextUnit) textUnitView {
	ids, steps := make([]uuid.UUID, len(unit.Steps)), make([]stepView, len(unit.Steps))
	for i, s := range unit.Steps {
		ids[i], steps[i] = s.ID, stepView{UnitView: learning.NewUnitView(path.Units[s.ID]), Type: s.Type}
	}
	group := path.Units[unit.ID]
	return textUnitView{GroupView: learning.NewGroupView(path, group, ids), Minutes: group.Minutes, Steps: steps}
}

// newRoadmap dựng lộ trình, và mô tả từng bài theo mã bài để các màn khác dẫn tới.
func newRoadmap(path learning.Path, units []service.TextUnit) (roadmapResponse, map[uuid.UUID]nextView) {
	response := roadmapResponse{Level: path.Level, Units: make([]textUnitView, len(units))}
	var all []uuid.UUID
	views := map[uuid.UUID]nextView{}
	for i, unit := range units {
		view := newTextUnitView(path, unit)
		for j, step := range view.Steps {
			all = append(all, step.ID)
			views[step.ID] = nextView{stepView: step, TextUnitID: view.ID, TextUnitTitleVi: view.TitleVi, Number: j + 1}
		}
		response.Units[i] = view
	}
	response.Progress = learning.NewProgressView(path, all)
	if next, ok := path.Next(all); ok {
		view := views[next.ID]
		response.Next = &view
	}
	return response, views
}

// Roadmap trả lộ trình theo bài khóa và bước nên học tiếp.
func (h *Handler) Roadmap(c echo.Context) error {
	path, units, err := h.svc.Roadmap(c.Request().Context(), identity.UserID(c))
	if err != nil {
		return learning.PublicError(err)
	}
	response, _ := newRoadmap(path, units)
	return c.JSON(http.StatusOK, response)
}

type textUnitResponse struct {
	textUnitView
	Dialogue []service.Line `json:"dialogue"`
}

type stepResponse struct {
	learning.LessonView
	service.Content
	Type            string         `json:"type"`
	TextUnitID      uuid.UUID      `json:"textUnitId"`
	TextUnitTitleVi string         `json:"textUnitTitleVi"`
	Dialogue        []service.Line `json:"dialogue"`
}

// Unit trả một bài khóa, hoặc nội dung của một bước trong bài khóa.
func (h *Handler) Unit(c echo.Context) error {
	id, err := learning.UnitID(c)
	if err != nil {
		return err
	}
	ctx, userID := c.Request().Context(), identity.UserID(c)
	path, units, err := h.svc.Roadmap(ctx, userID)
	if err != nil {
		return learning.PublicError(err)
	}
	for _, unit := range units {
		if unit.ID == id {
			dialogue, err := h.svc.Dialogue(ctx, id)
			if err != nil {
				return err
			}
			return c.JSON(http.StatusOK, textUnitResponse{textUnitView: newTextUnitView(path, unit), Dialogue: dialogue})
		}
		for _, step := range unit.Steps {
			if step.ID != id {
				continue
			}
			lesson, content, err := h.svc.Step(ctx, userID, id)
			if err != nil {
				return learning.PublicError(err)
			}
			dialogue, err := h.svc.Dialogue(ctx, unit.ID)
			if err != nil {
				return err
			}
			return c.JSON(http.StatusOK, stepResponse{
				LessonView: learning.NewLessonView(lesson), Content: content, Type: step.Type,
				TextUnitID: unit.ID, TextUnitTitleVi: path.Units[unit.ID].TitleVi, Dialogue: dialogue,
			})
		}
	}
	return learning.PublicError(learning.ErrNotFound)
}
