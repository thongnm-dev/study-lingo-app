package transport

import (
	"net/http"
	"slices"
	"strings"
	"time"
	"unicode"
	"unicode/utf8"

	"github.com/google/uuid"
	"github.com/labstack/echo/v4"

	"github.com/thongnm-dev/study-lingo-app/backend/internal/modules/identity/domain"
)

const maxDisplayName = 50

var (
	themes    = []string{"system", "light", "dark"}
	textSizes = []string{"medium", "large", "xlarge"}
)

type userResponse struct {
	ID          string          `json:"id"`
	Email       string          `json:"email"`
	DisplayName string          `json:"displayName"`
	Timezone    string          `json:"timezone"`
	Settings    domain.Settings `json:"settings"`
}

func toUser(u domain.User) userResponse {
	return userResponse{ID: u.ID.String(), Email: u.Email, DisplayName: u.DisplayName, Timezone: u.Timezone, Settings: u.Settings}
}

func (h *Handler) me(c echo.Context) error { return c.JSON(http.StatusOK, toUser(Session(c).User)) }

type profileRequest struct {
	DisplayName *string `json:"displayName"`
	Timezone    *string `json:"timezone"`
	Settings    struct {
		Theme         *string `json:"theme"`
		TextSize      *string `json:"textSize"`
		ReduceMotion  *bool   `json:"reduceMotion"`
		SoundEffects  *bool   `json:"soundEffects"`
		AutoplayAudio *bool   `json:"autoplayAudio"`
	} `json:"settings"`
}

func (h *Handler) updateMe(c echo.Context) error {
	var req profileRequest
	if err := c.Bind(&req); err != nil {
		return err
	}
	fields := map[string]any{}
	if req.DisplayName != nil {
		name := strings.TrimSpace(*req.DisplayName)
		req.DisplayName = &name
		if name == "" || utf8.RuneCountInString(name) > maxDisplayName || strings.ContainsFunc(name, unicode.IsControl) {
			fields["displayName"] = "Tên cần từ 1 đến 50 ký tự."
		}
	}
	if req.Timezone != nil && !validTimezone(*req.Timezone) {
		fields["timezone"] = "Múi giờ không hợp lệ."
	}
	if v := req.Settings.Theme; v != nil && !slices.Contains(themes, *v) {
		fields["theme"] = "Giao diện không hợp lệ."
	}
	if v := req.Settings.TextSize; v != nil && !slices.Contains(textSizes, *v) {
		fields["textSize"] = "Cỡ chữ không hợp lệ."
	}
	if err := invalid(fields); err != nil {
		return err
	}
	current := Session(c).User
	user, err := h.svc.UpdateProfile(c.Request().Context(), current.ID, domain.ProfileChange{
		DisplayName: req.DisplayName, Timezone: req.Timezone,
		Theme: req.Settings.Theme, TextSize: req.Settings.TextSize, ReduceMotion: req.Settings.ReduceMotion,
		SoundEffects: req.Settings.SoundEffects, AutoplayAudio: req.Settings.AutoplayAudio,
	})
	if err != nil {
		return err
	}
	user.Email = current.Email
	return c.JSON(http.StatusOK, toUser(user))
}

// validTimezone chỉ nhận tên theo cơ sở dữ liệu IANA. "Local" là múi giờ của máy chủ nên không hợp lệ.
func validTimezone(name string) bool {
	if name == "" || name == "Local" {
		return false
	}
	_, err := time.LoadLocation(name)
	return err == nil
}

func (h *Handler) changePassword(c echo.Context) error {
	var req struct {
		CurrentPassword string `json:"currentPassword"`
		Password        string `json:"password"`
	}
	if err := c.Bind(&req); err != nil {
		return err
	}
	fields := map[string]any{}
	if n := utf8.RuneCountInString(req.CurrentPassword); n == 0 || n > maxPassword {
		fields["currentPassword"] = "Nhập mật khẩu hiện tại."
	}
	checkPassword(fields, req.Password)
	if err := invalid(fields); err != nil {
		return err
	}
	if err := h.svc.ChangePassword(c.Request().Context(), Session(c), req.CurrentPassword, req.Password); err != nil {
		return publicError(err)
	}
	return c.NoContent(http.StatusNoContent)
}

type deviceResponse struct {
	ID         string          `json:"id"`
	Platform   domain.Platform `json:"platform"`
	Current    bool            `json:"current"`
	CreatedAt  time.Time       `json:"createdAt"`
	LastSeenAt time.Time       `json:"lastSeenAt"`
}

func (h *Handler) devices(c echo.Context) error {
	session := Session(c)
	devices, err := h.svc.Devices(c.Request().Context(), session.User.ID)
	if err != nil {
		return err
	}
	items := make([]deviceResponse, len(devices))
	for i, d := range devices {
		items[i] = deviceResponse{
			ID: d.ID.String(), Platform: d.Platform, Current: d.ID == session.ID,
			CreatedAt: d.CreatedAt.UTC(), LastSeenAt: d.LastSeenAt.UTC(),
		}
	}
	return c.JSON(http.StatusOK, map[string]any{"items": items})
}

func (h *Handler) revokeDevice(c echo.Context) error {
	id, err := uuid.Parse(c.Param("id"))
	if err != nil {
		return echo.ErrNotFound
	}
	if err := h.svc.RevokeDevice(c.Request().Context(), Session(c).User.ID, id); err != nil {
		return publicError(err)
	}
	return c.NoContent(http.StatusNoContent)
}
