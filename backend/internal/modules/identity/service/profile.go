package service

import (
	"context"
	"encoding/json"
	"errors"
	"fmt"

	"github.com/alexedwards/argon2id"
	"github.com/google/uuid"
	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgtype"

	"github.com/thongnm-dev/study-lingo-app/backend/internal/modules/identity/domain"
	"github.com/thongnm-dev/study-lingo-app/backend/internal/modules/identity/repository"
)

// UpdateProfile đổi các trường có giá trị và trả hồ sơ mới, không kèm email.
func (s *Service) UpdateProfile(ctx context.Context, userID uuid.UUID, change domain.ProfileChange) (domain.User, error) {
	// Chỉ ghi khóa được gửi, nên hai thiết bị đổi hai cài đặt khác nhau không đè lên nhau.
	settings, err := json.Marshal(struct {
		Theme         *string `json:"theme,omitempty"`
		TextSize      *string `json:"textSize,omitempty"`
		ReduceMotion  *bool   `json:"reduceMotion,omitempty"`
		SoundEffects  *bool   `json:"soundEffects,omitempty"`
		AutoplayAudio *bool   `json:"autoplayAudio,omitempty"`
	}{change.Theme, change.TextSize, change.ReduceMotion, change.SoundEffects, change.AutoplayAudio})
	if err != nil {
		return domain.User{}, fmt.Errorf("encode settings: %w", err)
	}
	row, err := s.q.UpdateProfile(ctx, repository.UpdateProfileParams{
		ID: userID, DisplayName: text(change.DisplayName), Timezone: text(change.Timezone), Settings: settings,
	})
	if err != nil {
		return domain.User{}, fmt.Errorf("update profile: %w", err)
	}
	user := domain.User{ID: userID, DisplayName: row.DisplayName, Timezone: row.Timezone}
	user.Settings, err = decodeSettings(row.Settings)
	return user, err
}

// ChangePassword đổi mật khẩu và đăng xuất các thiết bị khác.
func (s *Service) ChangePassword(ctx context.Context, session domain.ActiveSession, current, next string) error {
	userID := session.User.ID
	if err := s.limit(ctx, rule{key: "password:user:" + userID.String(), max: passwordChecks}); err != nil {
		return err
	}
	stored, err := s.q.PasswordHash(ctx, userID)
	if errors.Is(err, pgx.ErrNoRows) {
		return domain.ErrWrongPassword
	}
	if err != nil {
		return fmt.Errorf("load password: %w", err)
	}
	match, err := argon2id.ComparePasswordAndHash(current, stored.String)
	if err != nil {
		return fmt.Errorf("compare password: %w", err)
	}
	if !match {
		return domain.ErrWrongPassword
	}
	hash, err := argon2id.CreateHash(next, hashParams)
	if err != nil {
		return fmt.Errorf("hash password: %w", err)
	}
	return pgx.BeginFunc(ctx, s.pool, func(tx pgx.Tx) error {
		q := s.q.WithTx(tx)
		if err := q.SetPassword(ctx, repository.SetPasswordParams{UserID: userID, SecretHash: pgtype.Text{String: hash, Valid: true}}); err != nil {
			return fmt.Errorf("set password: %w", err)
		}
		if err := q.RevokeOtherSessions(ctx, repository.RevokeOtherSessionsParams{UserID: userID, KeepID: session.ID}); err != nil {
			return fmt.Errorf("revoke other sessions: %w", err)
		}
		return nil
	})
}

// Devices liệt kê các thiết bị đang đăng nhập, dùng gần nhất đứng trước.
func (s *Service) Devices(ctx context.Context, userID uuid.UUID) ([]domain.Device, error) {
	rows, err := s.q.ListSessions(ctx, userID)
	if err != nil {
		return nil, fmt.Errorf("list sessions: %w", err)
	}
	devices := make([]domain.Device, len(rows))
	for i, r := range rows {
		devices[i] = domain.Device{ID: r.ID, Platform: domain.Platform(r.Platform), CreatedAt: r.CreatedAt, LastSeenAt: r.LastSeenAt}
	}
	return devices, nil
}

// RevokeDevice đăng xuất một thiết bị của người dùng.
func (s *Service) RevokeDevice(ctx context.Context, userID, id uuid.UUID) error {
	n, err := s.q.RevokeUserSession(ctx, repository.RevokeUserSessionParams{ID: id, UserID: userID})
	if err != nil {
		return fmt.Errorf("revoke session: %w", err)
	}
	if n == 0 {
		return domain.ErrNotFound
	}
	return nil
}

func decodeSettings(raw []byte) (domain.Settings, error) {
	settings := domain.DefaultSettings()
	if err := json.Unmarshal(raw, &settings); err != nil {
		return settings, fmt.Errorf("decode settings: %w", err)
	}
	return settings, nil
}

func text(v *string) pgtype.Text {
	if v == nil {
		return pgtype.Text{}
	}
	return pgtype.Text{String: *v, Valid: true}
}
