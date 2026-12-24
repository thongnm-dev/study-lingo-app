// Package service đọc danh mục ngôn ngữ và cấp học.
package service

import (
	"context"
	"fmt"

	"github.com/jackc/pgx/v5/pgxpool"

	"github.com/thongnm-dev/study-lingo-app/backend/internal/modules/content/domain"
	"github.com/thongnm-dev/study-lingo-app/backend/internal/modules/content/repository"
)

// Service là nghiệp vụ nội dung.
type Service struct{ q *repository.Queries }

// New tạo Service.
func New(pool *pgxpool.Pool) *Service { return &Service{q: repository.New(pool)} }

// Languages trả mọi ngôn ngữ đang mở cùng các cấp.
func (s *Service) Languages(ctx context.Context) ([]domain.Language, error) {
	rows, err := s.q.ListLevels(ctx)
	if err != nil {
		return nil, fmt.Errorf("list levels: %w", err)
	}
	var languages []domain.Language
	for _, r := range rows {
		if n := len(languages); n == 0 || languages[n-1].Code != r.LanguageCode {
			languages = append(languages, domain.Language{Code: r.LanguageCode, NameVi: r.NameVi})
		}
		last := &languages[len(languages)-1]
		last.Levels = append(last.Levels, domain.Level{ID: r.ID, Code: r.Code, Open: r.IsOpen})
	}
	return languages, nil
}
