package service

import (
	"context"
	"fmt"
	"time"

	"github.com/thongnm-dev/study-lingo-app/backend/internal/modules/identity/domain"
	"github.com/thongnm-dev/study-lingo-app/backend/internal/modules/identity/repository"
)

// Mọi ngưỡng là giả định trong docs/06-architecture/api-design.md, cần đo lại khi có người dùng thật.
const (
	limitWindow       = 15 * time.Minute
	loginsPerDevice   = 10  // một email từ một địa chỉ mạng
	loginsPerAccount  = 100 // một email từ mọi địa chỉ, chặn dò mật khẩu phân tán mà không dễ khóa nhầm chủ tài khoản
	loginsPerAddress  = 50
	emailsPerAccount  = 5
	requestsPerSender = 20
	passwordChecks    = 10 // số lần nhập mật khẩu hiện tại khi đổi mật khẩu
)

type rule struct {
	key string
	max int32
}

func (s *Service) limitLogin(ctx context.Context, email, ip string) error {
	return s.limit(ctx,
		rule{key: "login:ip:" + ip, max: loginsPerAddress},
		rule{key: "login:device:" + ip + ":" + email, max: loginsPerDevice},
		rule{key: "login:email:" + email, max: loginsPerAccount},
	)
}

func (s *Service) limitEmail(ctx context.Context, email, ip string) error {
	return s.limit(ctx,
		rule{key: "mail:ip:" + ip, max: requestsPerSender},
		rule{key: "mail:email:" + email, max: emailsPerAccount},
	)
}

func (s *Service) limit(ctx context.Context, rules ...rule) error {
	if err := s.q.DeleteExpiredRateLimits(ctx); err != nil {
		return fmt.Errorf("clean rate limits: %w", err)
	}
	for _, r := range rules {
		row, err := s.q.HitRateLimit(ctx, repository.HitRateLimitParams{
			Key: hashToken(r.key), WindowSeconds: limitWindow.Seconds(),
		})
		if err != nil {
			return fmt.Errorf("count request: %w", err)
		}
		if row.Hits > r.max {
			return &domain.RateLimitedError{RetryAfter: time.Until(row.ResetsAt)}
		}
	}
	return nil
}
