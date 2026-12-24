// Package transport nhận yêu cầu HTTP của module identity.
package transport

import (
	"context"
	"errors"
	"fmt"
	"math"
	"net/http"
	"net/mail"
	"regexp"
	"slices"
	"strings"
	"time"
	"unicode/utf8"

	"github.com/google/uuid"
	"github.com/labstack/echo/v4"
	"github.com/labstack/echo/v4/middleware"

	"github.com/thongnm-dev/study-lingo-app/backend/internal/modules/identity/domain"
	"github.com/thongnm-dev/study-lingo-app/backend/internal/platform/apierror"
)

const (
	cookieName  = "langloop_session"
	minPassword = 8
	maxPassword = 128
	maxEmail    = 254
)

var codePattern = regexp.MustCompile(`^\d{6}$`)

// Service là phần nghiệp vụ mà Handler cần.
type Service interface {
	Register(ctx context.Context, email, password, ip string) (string, error)
	VerifyEmail(ctx context.Context, token, code string, platform domain.Platform) (domain.Session, error)
	Login(ctx context.Context, email, password, ip string, platform domain.Platform) (domain.Session, error)
	ForgotPassword(ctx context.Context, email, ip string) (string, error)
	VerifyResetCode(ctx context.Context, token, code string) (string, error)
	ResetPassword(ctx context.Context, token, password string) error
	Authenticate(ctx context.Context, token string) (domain.ActiveSession, error)
	UpdateProfile(ctx context.Context, userID uuid.UUID, change domain.ProfileChange) (domain.User, error)
	ChangePassword(ctx context.Context, session domain.ActiveSession, current, next string) error
	Devices(ctx context.Context, userID uuid.UUID) ([]domain.Device, error)
	RevokeDevice(ctx context.Context, userID, id uuid.UUID) error
	Logout(ctx context.Context, token string) error
}

// Handler phục vụ các đường dẫn tài khoản.
type Handler struct {
	svc          Service
	secureCookie bool
}

// New tạo Handler. secureCookie chỉ tắt trên máy cá nhân chạy HTTP.
func New(svc Service, secureCookie bool) *Handler {
	return &Handler{svc: svc, secureCookie: secureCookie}
}

// Routes khai báo đường dẫn.
func (h *Handler) Routes(e *echo.Echo) {
	g := e.Group("/v1", guard...)
	g.POST("/auth/register", h.register)
	g.POST("/auth/verify-email", h.verifyEmail)
	g.POST("/auth/login", h.login)
	g.POST("/auth/logout", h.logout)
	g.POST("/auth/password/forgot", h.forgotPassword)
	g.POST("/auth/password/verify", h.verifyResetCode)
	g.POST("/auth/password/reset", h.resetPassword)

	me := e.Group("/v1/me", h.SignedIn()...)
	me.GET("", h.me)
	me.PATCH("", h.updateMe)
	me.POST("/password", h.changePassword)
	me.GET("/sessions", h.devices)
	me.DELETE("/sessions/:id", h.revokeDevice)
}

// guard áp dụng cho mọi đường dẫn nhận yêu cầu từ trình duyệt hoặc app.
var guard = []echo.MiddlewareFunc{middleware.BodyLimit("16K"), rejectCrossOrigin, noStore}

// SignedIn là lớp bảo vệ cho đường dẫn cần đăng nhập, dùng cho cả module khác.
func (h *Handler) SignedIn() []echo.MiddlewareFunc {
	return append(slices.Clone(guard), h.requireSession)
}

const sessionKey = "identity.session"

func (h *Handler) requireSession(next echo.HandlerFunc) echo.HandlerFunc {
	return func(c echo.Context) error {
		token, fromCookie := sessionToken(c)
		session, err := h.svc.Authenticate(c.Request().Context(), token)
		if err != nil {
			return publicError(err)
		}
		if fromCookie && session.Renewed {
			h.setCookie(c, token, session.ExpiresAt)
		}
		c.Set(sessionKey, session)
		return next(c)
	}
}

// Session trả phiên của yêu cầu. Chỉ gọi trong đường dẫn có SignedIn.
func Session(c echo.Context) domain.ActiveSession { return c.Get(sessionKey).(domain.ActiveSession) }

// rejectCrossOrigin chặn trang Web khác gửi yêu cầu kèm cookie của người dùng. App không gửi
// Origin và Sec-Fetch-Site nên không bị ảnh hưởng.
func rejectCrossOrigin(next echo.HandlerFunc) echo.HandlerFunc {
	protection := http.NewCrossOriginProtection()
	return func(c echo.Context) error {
		if err := protection.Check(c.Request()); err != nil {
			return &apierror.Error{Status: http.StatusForbidden, Code: "FORBIDDEN", Message: "Yêu cầu không hợp lệ."}
		}
		return next(c)
	}
}

func noStore(next echo.HandlerFunc) echo.HandlerFunc {
	return func(c echo.Context) error {
		c.Response().Header().Set(echo.HeaderCacheControl, "no-store")
		return next(c)
	}
}

type registerRequest struct {
	Email        string `json:"email"`
	Password     string `json:"password"`
	AgeConfirmed bool   `json:"ageConfirmed"`
	AcceptTerms  bool   `json:"acceptTerms"`
}

type challengeResponse struct {
	VerificationToken string `json:"verificationToken"`
}

func (h *Handler) register(c echo.Context) error {
	var req registerRequest
	if err := c.Bind(&req); err != nil {
		return err
	}
	fields := map[string]any{}
	checkEmail(fields, req.Email)
	checkPassword(fields, req.Password)
	if !req.AgeConfirmed {
		fields["ageConfirmed"] = "Bạn cần đủ 16 tuổi để tạo tài khoản."
	}
	if !req.AcceptTerms {
		fields["acceptTerms"] = "Bạn cần đồng ý điều khoản và chính sách quyền riêng tư."
	}
	if err := invalid(fields); err != nil {
		return err
	}
	token, err := h.svc.Register(c.Request().Context(), req.Email, req.Password, c.RealIP())
	if err != nil {
		return publicError(err)
	}
	return c.JSON(http.StatusAccepted, challengeResponse{VerificationToken: token})
}

type verifyRequest struct {
	VerificationToken string          `json:"verificationToken"`
	Code              string          `json:"code"`
	Platform          domain.Platform `json:"platform"`
}

func (h *Handler) verifyEmail(c echo.Context) error {
	var req verifyRequest
	if err := c.Bind(&req); err != nil {
		return err
	}
	fields := map[string]any{}
	checkCode(fields, req.Code)
	checkPlatform(fields, req.Platform)
	if err := invalid(fields); err != nil {
		return err
	}
	session, err := h.svc.VerifyEmail(c.Request().Context(), req.VerificationToken, req.Code, req.Platform)
	if err != nil {
		return publicError(err)
	}
	return h.signedIn(c, http.StatusCreated, session, req.Platform)
}

type loginRequest struct {
	Email    string          `json:"email"`
	Password string          `json:"password"`
	Platform domain.Platform `json:"platform"`
}

func (h *Handler) login(c echo.Context) error {
	var req loginRequest
	if err := c.Bind(&req); err != nil {
		return err
	}
	fields := map[string]any{}
	checkEmail(fields, req.Email)
	checkPlatform(fields, req.Platform)
	if req.Password == "" {
		fields["password"] = "Nhập mật khẩu."
	}
	if err := invalid(fields); err != nil {
		return err
	}
	if utf8.RuneCountInString(req.Password) > maxPassword {
		return publicError(domain.ErrInvalidCredentials)
	}
	session, err := h.svc.Login(c.Request().Context(), req.Email, req.Password, c.RealIP(), req.Platform)
	if err != nil {
		return publicError(err)
	}
	return h.signedIn(c, http.StatusOK, session, req.Platform)
}

func (h *Handler) logout(c echo.Context) error {
	if token, _ := sessionToken(c); token != "" {
		if err := h.svc.Logout(c.Request().Context(), token); err != nil {
			return err
		}
	}
	h.setCookie(c, "", time.Unix(0, 0))
	return c.NoContent(http.StatusNoContent)
}

func (h *Handler) forgotPassword(c echo.Context) error {
	var req struct {
		Email string `json:"email"`
	}
	if err := c.Bind(&req); err != nil {
		return err
	}
	fields := map[string]any{}
	checkEmail(fields, req.Email)
	if err := invalid(fields); err != nil {
		return err
	}
	token, err := h.svc.ForgotPassword(c.Request().Context(), req.Email, c.RealIP())
	if err != nil {
		return publicError(err)
	}
	return c.JSON(http.StatusAccepted, challengeResponse{VerificationToken: token})
}

func (h *Handler) verifyResetCode(c echo.Context) error {
	var req struct {
		VerificationToken string `json:"verificationToken"`
		Code              string `json:"code"`
	}
	if err := c.Bind(&req); err != nil {
		return err
	}
	fields := map[string]any{}
	checkCode(fields, req.Code)
	if err := invalid(fields); err != nil {
		return err
	}
	token, err := h.svc.VerifyResetCode(c.Request().Context(), req.VerificationToken, req.Code)
	if err != nil {
		return publicError(err)
	}
	return c.JSON(http.StatusOK, map[string]string{"resetToken": token})
}

func (h *Handler) resetPassword(c echo.Context) error {
	var req struct {
		ResetToken string `json:"resetToken"`
		Password   string `json:"password"`
	}
	if err := c.Bind(&req); err != nil {
		return err
	}
	fields := map[string]any{}
	checkPassword(fields, req.Password)
	if err := invalid(fields); err != nil {
		return err
	}
	if err := h.svc.ResetPassword(c.Request().Context(), req.ResetToken, req.Password); err != nil {
		return publicError(err)
	}
	return c.NoContent(http.StatusNoContent)
}

type sessionResponse struct {
	User      userResponse `json:"user"`
	ExpiresAt time.Time    `json:"expiresAt"`
	// Token chỉ có với app. Web nhận phiên qua cookie HttpOnly.
	Token string `json:"token,omitempty"`
}

func (h *Handler) signedIn(c echo.Context, status int, session domain.Session, platform domain.Platform) error {
	body := sessionResponse{User: toUser(session.User), ExpiresAt: session.ExpiresAt.UTC()}
	if platform == domain.Web {
		h.setCookie(c, session.Token, session.ExpiresAt)
	} else {
		body.Token = session.Token
	}
	return c.JSON(status, body)
}

func (h *Handler) setCookie(c echo.Context, value string, expires time.Time) {
	c.SetCookie(&http.Cookie{
		Name: cookieName, Value: value, Path: "/", Expires: expires,
		HttpOnly: true, Secure: h.secureCookie, SameSite: http.SameSiteLaxMode,
	})
}

func sessionToken(c echo.Context) (token string, fromCookie bool) {
	if token, ok := strings.CutPrefix(c.Request().Header.Get(echo.HeaderAuthorization), "Bearer "); ok {
		return token, false
	}
	if cookie, err := c.Cookie(cookieName); err == nil {
		return cookie.Value, true
	}
	return "", false
}

func checkEmail(fields map[string]any, email string) {
	email = strings.TrimSpace(email)
	parsed, err := mail.ParseAddress(email)
	if err != nil || parsed.Address != email || len(email) > maxEmail {
		fields["email"] = "Email chưa đúng."
	}
}

func checkPassword(fields map[string]any, password string) {
	if n := utf8.RuneCountInString(password); n < minPassword || n > maxPassword {
		fields["password"] = fmt.Sprintf("Mật khẩu cần từ %d đến %d ký tự.", minPassword, maxPassword)
	}
}

func checkCode(fields map[string]any, code string) {
	if !codePattern.MatchString(code) {
		fields["code"] = "Mã gồm 6 chữ số."
	}
}

func checkPlatform(fields map[string]any, platform domain.Platform) {
	switch platform {
	case domain.Web, domain.IOS, domain.Android:
	default:
		fields["platform"] = "Nền tảng không hợp lệ."
	}
}

func invalid(fields map[string]any) error {
	if len(fields) == 0 {
		return nil
	}
	return &apierror.Error{
		Status: http.StatusBadRequest, Code: "VALIDATION_FAILED",
		Message: "Thông tin chưa hợp lệ. Bạn kiểm tra lại nhé.", Details: map[string]any{"fields": fields},
	}
}

func publicError(err error) error {
	var limited *domain.RateLimitedError
	switch {
	case errors.Is(err, domain.ErrInvalidCredentials):
		return &apierror.Error{Status: http.StatusUnauthorized, Code: "INVALID_CREDENTIALS", Message: "Email hoặc mật khẩu chưa đúng."}
	case errors.Is(err, domain.ErrInvalidCode):
		return &apierror.Error{Status: http.StatusBadRequest, Code: "CODE_INVALID", Message: "Mã không đúng hoặc đã hết hạn."}
	case errors.Is(err, domain.ErrNoSession):
		return &apierror.Error{Status: http.StatusUnauthorized, Code: "SESSION_EXPIRED", Message: "Phiên đăng nhập đã hết hạn. Bạn đăng nhập lại nhé."}
	case errors.Is(err, domain.ErrWrongPassword):
		return invalid(map[string]any{"currentPassword": "Mật khẩu hiện tại chưa đúng."})
	case errors.Is(err, domain.ErrNotFound):
		return echo.ErrNotFound
	case errors.As(err, &limited):
		minutes := int(math.Ceil(limited.RetryAfter.Minutes()))
		return &apierror.Error{
			Status: http.StatusTooManyRequests, Code: "RATE_LIMITED", RetryAfter: limited.RetryAfter,
			Message: fmt.Sprintf("Bạn đã thử nhiều lần. Bạn thử lại sau %d phút nhé.", minutes),
		}
	}
	return err
}
