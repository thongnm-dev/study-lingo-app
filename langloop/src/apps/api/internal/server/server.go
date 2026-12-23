// Package server dựng máy chủ HTTP và khai báo đường dẫn.
package server

import (
	"context"
	"errors"
	"net/http"
	"time"

	"github.com/labstack/echo/v4"
	"github.com/labstack/echo/v4/middleware"
	"github.com/rs/zerolog"
)

// Pinger kiểm tra kết nối cơ sở dữ liệu.
type Pinger interface {
	Ping(ctx context.Context) error
}

type errorBody struct {
	Code      string `json:"code"`
	Message   string `json:"message"`
	RequestID string `json:"requestId"`
}

// New tạo máy chủ với các đường dẫn đã đăng ký.
func New(db Pinger, log zerolog.Logger) *echo.Echo {
	e := echo.New()
	e.HideBanner, e.HidePort = true, true
	e.Server.ReadHeaderTimeout = 5 * time.Second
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
		if errors.As(err, &httpErr) {
			status = httpErr.Code
		}
		body := errorBody{RequestID: c.Response().Header().Get(echo.HeaderXRequestID)}
		switch {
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
