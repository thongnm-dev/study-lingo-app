// Package server dựng máy chủ HTTP và khai báo đường dẫn.
package server

import (
	"context"
	"errors"
	"math"
	"net/http"
	"strconv"
	"time"

	"github.com/labstack/echo/v4"
	"github.com/labstack/echo/v4/middleware"
	"github.com/rs/zerolog"

	"github.com/thongnm-dev/study-lingo-app/backend/internal/platform/apierror"
)

// Pinger kiểm tra kết nối cơ sở dữ liệu.
type Pinger interface {
	Ping(ctx context.Context) error
}

type errorBody struct {
	Code      string         `json:"code"`
	Message   string         `json:"message"`
	Details   map[string]any `json:"details,omitempty"`
	RequestID string         `json:"requestId"`
}

// New tạo máy chủ với đường dẫn kiểm tra và đường dẫn của các module.
func New(db Pinger, log zerolog.Logger, routes ...func(*echo.Echo)) *echo.Echo {
	e := echo.New()
	e.HideBanner, e.HidePort = true, true
	e.Server.ReadHeaderTimeout = 5 * time.Second
	// Chỉ tin X-Forwarded-For khi yêu cầu tới từ mạng nội bộ, tức là từ Web hoặc bộ cân bằng tải.
	e.IPExtractor = echo.ExtractIPFromXFFHeader()
	e.HTTPErrorHandler = handleError(log)
	e.Use(middleware.RequestID(), middleware.Recover())

	e.GET("/health/live", func(c echo.Context) error {
		return c.JSON(http.StatusOK, map[string]string{"status": "ok"})
	})
	e.GET("/health/ready", func(c echo.Context) error {
		ctx, cancel := context.WithTimeout(c.Request().Context(), 3*time.Second)
		defer cancel()
		if err := db.Ping(ctx); err != nil {
			log.Error().Err(err).Msg("database unavailable")
			return echo.NewHTTPError(http.StatusServiceUnavailable)
		}
		return c.JSON(http.StatusOK, map[string]string{"status": "ok"})
	})
	for _, register := range routes {
		register(e)
	}
	return e
}

// handleError trả lỗi theo mẫu ở docs/06-architecture/api-design.md, không để lộ lỗi nội bộ.
func handleError(log zerolog.Logger) echo.HTTPErrorHandler {
	return func(err error, c echo.Context) {
		if c.Response().Committed {
			return
		}
		status := http.StatusInternalServerError
		var httpErr *echo.HTTPError
		var apiErr *apierror.Error
		body := errorBody{RequestID: c.Response().Header().Get(echo.HeaderXRequestID)}
		if errors.As(err, &httpErr) {
			status = httpErr.Code
		}
		switch {
		case errors.As(err, &apiErr):
			status = apiErr.Status
			body.Code, body.Message, body.Details = apiErr.Code, apiErr.Message, apiErr.Details
			if apiErr.RetryAfter > 0 {
				c.Response().Header().Set(echo.HeaderRetryAfter, strconv.Itoa(int(math.Ceil(apiErr.RetryAfter.Seconds()))))
			}
		case status == http.StatusNotFound:
			body.Code, body.Message = "NOT_FOUND", "Không tìm thấy nội dung này."
		case status == http.StatusServiceUnavailable:
			body.Code, body.Message = "UNAVAILABLE", "Hệ thống đang bận. Bạn thử lại sau ít phút nhé."
		case status >= http.StatusInternalServerError:
			body.Code, body.Message = "INTERNAL", "Có lỗi xảy ra. Bạn thử lại nhé."
			log.Error().Err(err).Str("request_id", body.RequestID).Msg("request failed")
		default:
			body.Code, body.Message = "BAD_REQUEST", "Yêu cầu không hợp lệ."
		}
		if err := c.JSON(status, map[string]errorBody{"error": body}); err != nil {
			log.Error().Err(err).Msg("write error response")
		}
	}
}
