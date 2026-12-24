// Package service đọc danh mục và bài học, và ghi bài học khi nhập nội dung.
package service

import (
	"cmp"
	"context"
	"fmt"
	"slices"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5/pgxpool"

	"github.com/thongnm-dev/study-lingo-app/backend/internal/modules/content/domain"
	"github.com/thongnm-dev/study-lingo-app/backend/internal/modules/content/repository"
)

// Service là nghiệp vụ nội dung.
type Service struct {
	q *repository.Queries
	// statuses là các trạng thái người học được thấy.
	statuses []string
}

// New tạo Service. showDrafts cho người học thấy cả bài chưa duyệt, chỉ dùng khi chạy thử.
func New(pool *pgxpool.Pool, showDrafts bool) *Service {
	statuses := []string{domain.Published}
	if showDrafts {
		statuses = append(statuses, "draft", "in_review")
	}
	return &Service{q: repository.New(pool), statuses: statuses}
}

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

// Units trả mọi nhóm, bài và bước mà người học được thấy ở một cấp.
func (s *Service) Units(ctx context.Context, lang string, level uuid.UUID) ([]domain.Unit, error) {
	rows, err := s.q.ListUnits(ctx, repository.ListUnitsParams{LanguageCode: lang, LevelID: level, Statuses: s.statuses})
	if err != nil {
		return nil, fmt.Errorf("list units: %w", err)
	}
	units := make([]domain.Unit, len(rows))
	for i, r := range rows {
		units[i] = domain.Unit{
			ID: r.ID, Lang: lang, LevelID: level, Kind: r.Kind, Slug: r.Slug, TitleVi: r.TitleVi, IntroVi: r.IntroVi,
			Minutes: r.EstMinutes.Int16, PassRatio: r.PassRatio, Status: r.Status, Requires: r.Requires,
		}
	}
	return units, nil
}

// Items trả các mục học của các bài kèm câu ví dụ, theo thứ tự bài rồi thứ tự trong bài.
func (s *Service) Items(ctx context.Context, units ...uuid.UUID) ([]domain.Item, error) {
	rows, err := s.q.ListUnitItems(ctx, repository.ListUnitItemsParams{UnitIds: units, Statuses: s.statuses})
	if err != nil {
		return nil, fmt.Errorf("list items: %w", err)
	}
	items := make([]domain.Item, len(rows))
	for i, r := range rows {
		items[i] = domain.Item{ID: r.ID, UnitID: r.UnitID, Kind: r.Kind, Slug: r.Slug, Label: r.Label}
	}
	return items, s.addExamples(ctx, items)
}

// ItemsByID trả các mục học mà người học được thấy, theo thứ tự của ids. Mục đã gỡ thì bị bỏ qua.
func (s *Service) ItemsByID(ctx context.Context, lang string, ids []uuid.UUID) ([]domain.Item, error) {
	rows, err := s.q.ListItems(ctx, repository.ListItemsParams{LanguageCode: lang, Ids: ids, Statuses: s.statuses})
	if err != nil {
		return nil, fmt.Errorf("list items by id: %w", err)
	}
	items := make([]domain.Item, len(rows))
	for i, r := range rows {
		items[i] = domain.Item{ID: r.ID, Kind: r.Kind, Slug: r.Slug, Label: r.Label}
	}
	slices.SortFunc(items, func(a, b domain.Item) int { return cmp.Compare(slices.Index(ids, a.ID), slices.Index(ids, b.ID)) })
	return items, s.addExamples(ctx, items)
}

// ItemKinds trả loại của các mục học mà người học được thấy, theo mã mục.
func (s *Service) ItemKinds(ctx context.Context, lang string, ids []uuid.UUID) (map[uuid.UUID]string, error) {
	rows, err := s.q.ListItems(ctx, repository.ListItemsParams{LanguageCode: lang, Ids: ids, Statuses: s.statuses})
	if err != nil {
		return nil, fmt.Errorf("list item kinds: %w", err)
	}
	kinds := make(map[uuid.UUID]string, len(rows))
	for _, r := range rows {
		kinds[r.ID] = r.Kind
	}
	return kinds, nil
}

func (s *Service) addExamples(ctx context.Context, items []domain.Item) error {
	ids, index := make([]uuid.UUID, len(items)), map[uuid.UUID]int{}
	for i := range items {
		items[i].Examples = []domain.Example{}
		ids[i], index[items[i].ID] = items[i].ID, i
	}
	examples, err := s.q.ListExamples(ctx, ids)
	if err != nil {
		return fmt.Errorf("list examples: %w", err)
	}
	for _, e := range examples {
		item := &items[index[e.ItemID]]
		item.Examples = append(item.Examples, domain.Example{Text: e.Text, Pinyin: e.Pinyin, Vi: e.TranslationVi, Audio: e.Audio})
	}
	return nil
}

// ItemQuestions trả các câu đang dùng để luyện một mục học.
func (s *Service) ItemQuestions(ctx context.Context, item uuid.UUID) ([]domain.Question, error) {
	rows, err := s.q.ListItemQuestions(ctx, repository.ListItemQuestionsParams{ItemID: item, Statuses: s.statuses})
	if err != nil {
		return nil, fmt.Errorf("list item questions: %w", err)
	}
	questions := make([]domain.Question, len(rows))
	for i, r := range rows {
		questions[i] = domain.Question{
			ID: r.ID, QuestionID: r.QuestionID, Slug: r.Slug, Stage: r.Stage, Skill: r.Skill, Type: r.Type, Prompt: r.Prompt,
			Answer: r.AnswerKey, ExplainVi: r.ExplanationVi.String, Status: r.Status, Current: true,
		}
	}
	return questions, nil
}

// Questions trả câu hỏi của một bài, kể cả bản cũ.
func (s *Service) Questions(ctx context.Context, unit uuid.UUID) ([]domain.Question, error) {
	rows, err := s.q.ListQuestions(ctx, unit)
	if err != nil {
		return nil, fmt.Errorf("list questions: %w", err)
	}
	questions := make([]domain.Question, len(rows))
	for i, r := range rows {
		questions[i] = domain.Question{
			ID: r.ID, QuestionID: r.QuestionID, Slug: r.Slug, Stage: r.Stage, Skill: r.Skill, Type: r.Type, Prompt: r.Prompt,
			Answer: r.AnswerKey, ExplainVi: r.ExplanationVi.String, Status: r.Status, Current: r.Status != "retired", Items: r.Items,
		}
	}
	return questions, nil
}

// Sounds trả khóa lưu trữ của các bản thu.
func (s *Service) Sounds(ctx context.Context, ids []uuid.UUID) (map[uuid.UUID]string, error) {
	rows, err := s.q.ListAssets(ctx, ids)
	if err != nil {
		return nil, fmt.Errorf("list assets: %w", err)
	}
	keys := make(map[uuid.UUID]string, len(rows))
	for _, r := range rows {
		keys[r.ID] = r.StorageKey
	}
	return keys, nil
}
