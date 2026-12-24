// Package service xử lý đăng ký, đăng nhập và phiên.
package service

import (
	"context"
	"crypto/subtle"
	"errors"
	"fmt"
	"strings"
	"time"

	"github.com/alexedwards/argon2id"
	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgconn"
	"github.com/jackc/pgx/v5/pgtype"
	"github.com/jackc/pgx/v5/pgxpool"
	"github.com/riverqueue/river"

	"github.com/thongnm-dev/study-lingo-app/backend/internal/modules/identity/domain"
	"github.com/thongnm-dev/study-lingo-app/backend/internal/modules/identity/repository"
	"github.com/thongnm-dev/study-lingo-app/backend/internal/platform/mail"
)

const (
	// CodeTTL là thời hạn của mã gửi qua email.
	CodeTTL = 15 * time.Minute
	// MaxCodeAttempts là số lần nhập mã tối đa cho một lần gửi.
	MaxCodeAttempts = 5
	sessionTTL      = 30 * 24 * time.Hour
	renewAfter      = 24 * time.Hour
	// defaultTimezone trùng với giá trị mặc định của identity.user_account.
	defaultTimezone = "Asia/Ho_Chi_Minh"
	// termsVersion là bản nháp. Đổi khi có điều khoản đã qua pháp lý.
	termsVersion = "draft-1"

	purposeRegister   = "register"
	purposeResetCode  = "reset_code"
	purposeResetReady = "reset_ready"

	uniqueViolation = "23505"
)

// Service là nghiệp vụ tài khoản.
type Service struct {
	pool      *pgxpool.Pool
	q         *repository.Queries
	jobs      *river.Client[pgx.Tx]
	dummyHash string
}

// New tạo Service.
func New(pool *pgxpool.Pool, jobs *river.Client[pgx.Tx]) (*Service, error) {
	dummy, err := argon2id.CreateHash(newToken(), hashParams)
	if err != nil {
		return nil, fmt.Errorf("create dummy hash: %w", err)
	}
	return &Service{pool: pool, q: repository.New(pool), jobs: jobs, dummyHash: dummy}, nil
}

// Register gửi mã xác minh và trả token của lần đăng ký. Chưa tạo tài khoản cho tới khi mã đúng.
// Email đã có tài khoản thì nhận thư hướng dẫn, còn kết quả trả về vẫn giống hệt.
func (s *Service) Register(ctx context.Context, email, password, ip string) (string, error) {
	email = normalizeEmail(email)
	if err := s.limitEmail(ctx, email, ip); err != nil {
		return "", err
	}
	hash, err := argon2id.CreateHash(password, hashParams)
	if err != nil {
		return "", fmt.Errorf("hash password: %w", err)
	}
	exists, err := s.q.EmailExists(ctx, email)
	if err != nil {
		return "", fmt.Errorf("check email: %w", err)
	}
	return s.challenge(ctx, purposeRegister, email, pgtype.Text{String: hash, Valid: true}, func(code string) *mail.Args {
		if exists {
			return &mail.Args{To: email, Subject: "Bạn đã có tài khoản LangLoop", Body: existingAccountBody}
		}
		return &mail.Args{To: email, Subject: code + " là mã xác minh LangLoop", Body: fmt.Sprintf(verifyBody, code)}
	})
}

// VerifyEmail tạo tài khoản khi mã đúng rồi đăng nhập luôn.
func (s *Service) VerifyEmail(ctx context.Context, token, code string, platform domain.Platform) (domain.Session, error) {
	if err := s.checkCode(ctx, purposeRegister, token, code); err != nil {
		return domain.Session{}, err
	}
	var session domain.Session
	err := pgx.BeginFunc(ctx, s.pool, func(tx pgx.Tx) error {
		q := s.q.WithTx(tx)
		pending, err := consume(ctx, q, purposeRegister, token)
		if err != nil {
			return err
		}
		name, _, _ := strings.Cut(pending.Email, "@")
		id, err := q.CreateUser(ctx, repository.CreateUserParams{Email: pending.Email, DisplayName: name})
		if err != nil {
			return fmt.Errorf("create user: %w", err)
		}
		if err := q.CreatePasswordIdentity(ctx, repository.CreatePasswordIdentityParams{
			UserID: id, Email: pending.Email, SecretHash: pending.PasswordHash,
		}); err != nil {
			return fmt.Errorf("create identity: %w", err)
		}
		if err := q.CreateConsents(ctx, repository.CreateConsentsParams{
			UserID: id, Purposes: []string{"terms", "privacy", "age_16"}, Version: termsVersion,
		}); err != nil {
			return fmt.Errorf("create consents: %w", err)
		}
		session, err = startSession(ctx, q, domain.User{
			ID: id, Email: pending.Email, DisplayName: name, Timezone: defaultTimezone, Settings: domain.DefaultSettings(),
		}, platform)
		return err
	})
	var pgErr *pgconn.PgError
	if errors.As(err, &pgErr) && pgErr.Code == uniqueViolation {
		// Hai lần đăng ký cùng email: lần xác minh trước đã tạo tài khoản.
		return domain.Session{}, domain.ErrInvalidCode
	}
	return session, err
}

// Login đăng nhập bằng email và mật khẩu.
func (s *Service) Login(ctx context.Context, email, password, ip string, platform domain.Platform) (domain.Session, error) {
	email = normalizeEmail(email)
	if err := s.limitLogin(ctx, email, ip); err != nil {
		return domain.Session{}, err
	}
	account, err := s.q.PasswordLogin(ctx, email)
	found := err == nil
	if err != nil && !errors.Is(err, pgx.ErrNoRows) {
		return domain.Session{}, fmt.Errorf("load account: %w", err)
	}
	hash := account.SecretHash.String
	if !found {
		// Vẫn băm để thời gian trả lời không cho biết email có tồn tại.
		hash = s.dummyHash
	}
	match, err := argon2id.ComparePasswordAndHash(password, hash)
	if err != nil {
		return domain.Session{}, fmt.Errorf("compare password: %w", err)
	}
	if !found || !match {
		return domain.Session{}, domain.ErrInvalidCredentials
	}
	settings, err := decodeSettings(account.Settings)
	if err != nil {
		return domain.Session{}, err
	}
	return startSession(ctx, s.q, domain.User{
		ID: account.ID, Email: account.Email, DisplayName: account.DisplayName, Timezone: account.Timezone, Settings: settings,
	}, platform)
}

// ForgotPassword gửi mã đặt lại nếu email có tài khoản. Kết quả trả về giống nhau trong cả hai trường hợp.
func (s *Service) ForgotPassword(ctx context.Context, email, ip string) (string, error) {
	email = normalizeEmail(email)
	if err := s.limitEmail(ctx, email, ip); err != nil {
		return "", err
	}
	exists, err := s.q.EmailExists(ctx, email)
	if err != nil {
		return "", fmt.Errorf("check email: %w", err)
	}
	return s.challenge(ctx, purposeResetCode, email, pgtype.Text{}, func(code string) *mail.Args {
		if !exists {
			return nil
		}
		return &mail.Args{To: email, Subject: code + " là mã đặt lại mật khẩu LangLoop", Body: fmt.Sprintf(resetBody, code)}
	})
}

// VerifyResetCode đổi mã đúng lấy token cho phép đặt mật khẩu mới.
func (s *Service) VerifyResetCode(ctx context.Context, token, code string) (string, error) {
	if err := s.checkCode(ctx, purposeResetCode, token, code); err != nil {
		return "", err
	}
	ready := newToken()
	err := pgx.BeginFunc(ctx, s.pool, func(tx pgx.Tx) error {
		q := s.q.WithTx(tx)
		pending, err := consume(ctx, q, purposeResetCode, token)
		if err != nil {
			return err
		}
		return q.CreateChallenge(ctx, repository.CreateChallengeParams{
			TokenHash: hashToken(ready), Purpose: purposeResetReady, Email: pending.Email, ExpiresAt: time.Now().Add(CodeTTL),
		})
	})
	return ready, err
}

// ResetPassword đặt mật khẩu mới và đăng xuất mọi thiết bị.
func (s *Service) ResetPassword(ctx context.Context, token, password string) error {
	hash, err := argon2id.CreateHash(password, hashParams)
	if err != nil {
		return fmt.Errorf("hash password: %w", err)
	}
	return pgx.BeginFunc(ctx, s.pool, func(tx pgx.Tx) error {
		q := s.q.WithTx(tx)
		pending, err := consume(ctx, q, purposeResetReady, token)
		if err != nil {
			return err
		}
		userID, err := q.UpdatePassword(ctx, repository.UpdatePasswordParams{
			Email: pending.Email, SecretHash: pgtype.Text{String: hash, Valid: true},
		})
		if errors.Is(err, pgx.ErrNoRows) {
			return domain.ErrInvalidCode
		}
		if err != nil {
			return fmt.Errorf("update password: %w", err)
		}
		if err := q.RevokeUserSessions(ctx, userID); err != nil {
			return fmt.Errorf("revoke sessions: %w", err)
		}
		return nil
	})
}

// Authenticate trả phiên và người dùng. Phiên còn dùng thì tự gia hạn, mỗi ngày nhiều nhất một lần.
func (s *Service) Authenticate(ctx context.Context, token string) (domain.ActiveSession, error) {
	row, err := s.q.SessionUser(ctx, hashToken(token))
	if errors.Is(err, pgx.ErrNoRows) {
		return domain.ActiveSession{}, domain.ErrNoSession
	}
	if err != nil {
		return domain.ActiveSession{}, fmt.Errorf("load session: %w", err)
	}
	settings, err := decodeSettings(row.Settings)
	if err != nil {
		return domain.ActiveSession{}, err
	}
	session := domain.ActiveSession{ID: row.SessionID, ExpiresAt: row.ExpiresAt, User: domain.User{
		ID: row.ID, Email: row.Email, DisplayName: row.DisplayName, Timezone: row.Timezone, Settings: settings,
	}}
	if time.Until(row.ExpiresAt) < sessionTTL-renewAfter {
		session.ExpiresAt, session.Renewed = time.Now().Add(sessionTTL), true
		if err := s.q.RenewSession(ctx, repository.RenewSessionParams{ID: row.SessionID, ExpiresAt: session.ExpiresAt}); err != nil {
			return domain.ActiveSession{}, fmt.Errorf("renew session: %w", err)
		}
	}
	return session, nil
}

// Logout thu hồi phiên, có hiệu lực ngay ở yêu cầu kế tiếp.
func (s *Service) Logout(ctx context.Context, token string) error {
	if err := s.q.RevokeSession(ctx, hashToken(token)); err != nil {
		return fmt.Errorf("revoke session: %w", err)
	}
	return nil
}

// challenge lưu mã và xếp email vào hàng đợi trong cùng giao dịch. message trả nil thì không gửi gì.
func (s *Service) challenge(ctx context.Context, purpose, email string, passwordHash pgtype.Text, message func(code string) *mail.Args) (string, error) {
	code, err := newCode()
	if err != nil {
		return "", err
	}
	if err := s.q.DeleteExpiredChallenges(ctx); err != nil {
		return "", fmt.Errorf("clean challenges: %w", err)
	}
	token := newToken()
	err = pgx.BeginFunc(ctx, s.pool, func(tx pgx.Tx) error {
		if err := s.q.WithTx(tx).CreateChallenge(ctx, repository.CreateChallengeParams{
			TokenHash: hashToken(token), Purpose: purpose, Email: email, CodeHash: hashCode(token, code),
			PasswordHash: passwordHash, ExpiresAt: time.Now().Add(CodeTTL),
		}); err != nil {
			return fmt.Errorf("create challenge: %w", err)
		}
		args := message(code)
		if args == nil {
			return nil
		}
		if _, err := s.jobs.InsertTx(ctx, tx, *args, nil); err != nil {
			return fmt.Errorf("queue email: %w", err)
		}
		return nil
	})
	return token, err
}

func (s *Service) checkCode(ctx context.Context, purpose, token, code string) error {
	row, err := s.q.TryChallenge(ctx, repository.TryChallengeParams{
		TokenHash: hashToken(token), Purpose: purpose, MaxAttempts: MaxCodeAttempts,
	})
	if errors.Is(err, pgx.ErrNoRows) {
		return domain.ErrInvalidCode
	}
	if err != nil {
		return fmt.Errorf("load challenge: %w", err)
	}
	if subtle.ConstantTimeCompare([]byte(row), []byte(hashCode(token, code))) != 1 {
		return domain.ErrInvalidCode
	}
	return nil
}

func consume(ctx context.Context, q *repository.Queries, purpose, token string) (repository.ConsumeChallengeRow, error) {
	row, err := q.ConsumeChallenge(ctx, repository.ConsumeChallengeParams{TokenHash: hashToken(token), Purpose: purpose})
	if errors.Is(err, pgx.ErrNoRows) {
		return row, domain.ErrInvalidCode
	}
	if err != nil {
		return row, fmt.Errorf("consume challenge: %w", err)
	}
	return row, nil
}

func startSession(ctx context.Context, q *repository.Queries, user domain.User, platform domain.Platform) (domain.Session, error) {
	session := domain.Session{Token: newToken(), ExpiresAt: time.Now().Add(sessionTTL), User: user}
	if err := q.CreateSession(ctx, repository.CreateSessionParams{
		UserID: user.ID, TokenHash: hashToken(session.Token), Platform: string(platform), ExpiresAt: session.ExpiresAt,
	}); err != nil {
		return domain.Session{}, fmt.Errorf("create session: %w", err)
	}
	return session, nil
}

func normalizeEmail(email string) string { return strings.ToLower(strings.TrimSpace(email)) }
