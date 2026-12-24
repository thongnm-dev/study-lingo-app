// Package service quản lý các ngôn ngữ người học đã thêm.
package service

import (
	"context"
	"encoding/json"
	"fmt"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5/pgtype"
	"github.com/jackc/pgx/v5/pgxpool"

	"github.com/thongnm-dev/study-lingo-app/backend/internal/modules/content"
	"github.com/thongnm-dev/study-lingo-app/backend/internal/modules/learning/domain"
	"github.com/thongnm-dev/study-lingo-app/backend/internal/modules/learning/repository"
)

// Catalog là danh mục ngôn ngữ, cấp học và bài học.
type Catalog interface {
	Languages(ctx context.Context) ([]content.Language, error)
	Units(ctx context.Context, lang string, level uuid.UUID) ([]content.Unit, error)
	Items(ctx context.Context, units ...uuid.UUID) ([]content.Item, error)
	ItemsByID(ctx context.Context, lang string, ids []uuid.UUID) ([]content.Item, error)
	ItemKinds(ctx context.Context, lang string, ids []uuid.UUID) (map[uuid.UUID]string, error)
	Questions(ctx context.Context, unit uuid.UUID) ([]content.Question, error)
}

// Service là nghiệp vụ học tập.
type Service struct {
	pool    *pgxpool.Pool
	q       *repository.Queries
	catalog Catalog
}

// New tạo Service.
func New(pool *pgxpool.Pool, catalog Catalog) *Service {
	return &Service{pool: pool, q: repository.New(pool), catalog: catalog}
}

type settings struct {
	KnowsKana *bool `json:"knowsKana,omitempty"`
}

// Enrollments trả các ngôn ngữ đã thêm, kể cả ngôn ngữ đang ẩn. Mở gần nhất đứng trước.
func (s *Service) Enrollments(ctx context.Context, userID uuid.UUID) ([]domain.Enrollment, error) {
	languages, err := s.catalog.Languages(ctx)
	if err != nil {
		return nil, err
	}
	rows, err := s.q.ListEnrollments(ctx, userID)
	if err != nil {
		return nil, fmt.Errorf("list enrollments: %w", err)
	}
	enrollments := make([]domain.Enrollment, len(rows))
	for i, r := range rows {
		if enrollments[i], err = toDomain(repository.SaveEnrollmentRow(r), languages); err != nil {
			return nil, err
		}
	}
	return enrollments, nil
}

// Save thêm ngôn ngữ hoặc đổi mục tiêu của ngôn ngữ đã thêm.
func (s *Service) Save(ctx context.Context, userID uuid.UUID, lang string, change domain.Change) (domain.Enrollment, error) {
	languages, err := s.catalog.Languages(ctx)
	if err != nil {
		return domain.Enrollment{}, err
	}
	params := repository.SaveEnrollmentParams{UserID: userID, LanguageCode: lang}
	if params.DefaultLevelID, params.LevelID, err = pickLevel(languages, lang, change.Level); err != nil {
		return domain.Enrollment{}, err
	}
	if params.Settings, err = json.Marshal(settings{KnowsKana: change.KnowsKana}); err != nil {
		return domain.Enrollment{}, fmt.Errorf("encode settings: %w", err)
	}
	if change.Reason != nil {
		params.Reason = pgtype.Text{String: *change.Reason, Valid: true}
	}
	if change.DailyMinutes != nil {
		params.DailyMinutes = pgtype.Int2{Int16: *change.DailyMinutes, Valid: true}
	}
	if change.Hidden != nil {
		params.IsHidden = pgtype.Bool{Bool: *change.Hidden, Valid: true}
	}
	row, err := s.q.SaveEnrollment(ctx, params)
	if err != nil {
		return domain.Enrollment{}, fmt.Errorf("save enrollment: %w", err)
	}
	return toDomain(row, languages)
}

// Open ghi nhận người học vừa mở trung tâm này, để lần sau đưa nó lên đầu.
func (s *Service) Open(ctx context.Context, userID uuid.UUID, lang string) error {
	n, err := s.q.OpenEnrollment(ctx, repository.OpenEnrollmentParams{UserID: userID, LanguageCode: lang})
	if err != nil {
		return fmt.Errorf("open enrollment: %w", err)
	}
	if n == 0 {
		return domain.ErrNotEnrolled
	}
	return nil
}

// pickLevel trả cấp mở đầu tiên của ngôn ngữ và cấp người học chọn, nếu có.
func pickLevel(languages []content.Language, lang string, code *string) (first uuid.UUID, chosen pgtype.UUID, err error) {
	for _, l := range languages {
		if l.Code != lang {
			continue
		}
		for _, level := range l.Levels {
			if !level.Open {
				continue
			}
			if first == uuid.Nil {
				first = level.ID
			}
			if code != nil && level.Code == *code {
				chosen = pgtype.UUID{Bytes: level.ID, Valid: true}
			}
		}
		if first == uuid.Nil || (code != nil && !chosen.Valid) {
			return first, chosen, domain.ErrLevelClosed
		}
		return first, chosen, nil
	}
	return first, chosen, domain.ErrUnknownLanguage
}

func toDomain(r repository.SaveEnrollmentRow, languages []content.Language) (domain.Enrollment, error) {
	var set settings
	if err := json.Unmarshal(r.Settings, &set); err != nil {
		return domain.Enrollment{}, fmt.Errorf("decode settings: %w", err)
	}
	e := domain.Enrollment{
		Lang: r.LanguageCode, Reason: r.Reason.String, DailyMinutes: r.DailyMinutes,
		KnowsKana: set.KnowsKana != nil && *set.KnowsKana, Hidden: r.IsHidden, LastOpenedAt: r.LastOpenedAt,
	}
	for _, l := range languages {
		for _, level := range l.Levels {
			if level.ID == r.CurrentLevelID {
				e.Level = level.Code
			}
		}
	}
	return e, nil
}
