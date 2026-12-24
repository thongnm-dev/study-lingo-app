package service

import (
	"context"
	"slices"
	"strings"
	"time"

	"github.com/google/uuid"

	"github.com/thongnm-dev/study-lingo-app/backend/internal/modules/content"
	"github.com/thongnm-dev/study-lingo-app/backend/internal/modules/learning"
)

// maxRelated là số từ liên quan tối đa.
const maxRelated = 6

// Library là các từ hoặc mẫu câu của cấp đang học để tra cứu, không phụ thuộc bài đã mở hay chưa.
type Library struct {
	Path   learning.Path
	Stages []Stage
	Content
	// Lessons cho biết mỗi mục được dạy ở bài nào, theo mã mục.
	Lessons map[uuid.UUID]uuid.UUID
	Cards   map[uuid.UUID]learning.Card
}

// library đọc các mục của cấp đang học theo thứ tự lộ trình. pick chọn mục cần trả.
func (s *Service) library(ctx context.Context, userID uuid.UUID, pick func(all []content.Item) []content.Item) (Library, error) {
	path, groups, err := s.Roadmap(ctx, userID)
	if err != nil {
		return Library{}, err
	}
	var units []uuid.UUID
	for _, group := range groups {
		for _, l := range group.Lessons {
			units = append(units, l.ID)
		}
	}
	items, err := s.catalog.Items(ctx, units...)
	if err != nil {
		return Library{}, err
	}
	items = pick(items)
	out := Library{Path: path, Stages: groups, Lessons: map[uuid.UUID]uuid.UUID{}}
	ids := make([]uuid.UUID, len(items))
	for i, item := range items {
		ids[i], out.Lessons[item.ID] = item.ID, item.UnitID
	}
	if out.Content, err = s.load(ctx, items); err != nil {
		return out, err
	}
	out.Cards, err = s.study.Cards(ctx, userID, lang, ids)
	return out, err
}

func only(kind string) func([]content.Item) []content.Item {
	return func(all []content.Item) []content.Item {
		return slices.DeleteFunc(all, func(item content.Item) bool { return item.Kind != kind })
	}
}

func find(all []content.Item, kind string, id uuid.UUID) (content.Item, bool) {
	i := slices.IndexFunc(all, func(item content.Item) bool { return item.Kind == kind && item.ID == id })
	if i < 0 {
		return content.Item{}, false
	}
	return all[i], true
}

// Vocabulary trả mọi từ của cấp đang học.
func (s *Service) Vocabulary(ctx context.Context, userID uuid.UUID) (Library, error) {
	return s.library(ctx, userID, only(kindVocab))
}

// GrammarPoints trả mọi mẫu câu của cấp đang học.
func (s *Service) GrammarPoints(ctx context.Context, userID uuid.UUID) (Library, error) {
	return s.library(ctx, userID, only(kindGrammar))
}

// Word trả một từ ở đầu Vocab, sau đó là các từ cùng cấp có chung chữ Hán, và các chữ tạo nên từ.
func (s *Service) Word(ctx context.Context, userID, id uuid.UUID) (Library, error) {
	out, err := s.library(ctx, userID, func(all []content.Item) []content.Item {
		word, ok := find(all, kindVocab, id)
		if !ok {
			return nil
		}
		picked := []content.Item{word}
		for _, item := range all {
			switch {
			case item.ID == word.ID:
			case item.Kind == kindVocab && len(picked) <= maxRelated && learning.ShareHan(word.Label, item.Label):
				picked = append(picked, item)
			}
		}
		for _, item := range all {
			if item.Kind == kindKanji && strings.Contains(word.Label, item.Label) {
				picked = append(picked, item)
			}
		}
		return picked
	})
	if err == nil && len(out.Vocab) == 0 {
		err = learning.ErrNotFound
	}
	return out, err
}

// GrammarPoint trả một mẫu câu và các câu hỏi để luyện mẫu đó.
func (s *Service) GrammarPoint(ctx context.Context, userID, id uuid.UUID) (Library, []content.Question, error) {
	out, err := s.library(ctx, userID, func(all []content.Item) []content.Item {
		if point, ok := find(all, kindGrammar, id); ok {
			return []content.Item{point}
		}
		return nil
	})
	if err != nil {
		return out, nil, err
	}
	if len(out.Grammar) == 0 {
		return out, nil, learning.ErrNotFound
	}
	questions, err := s.catalog.ItemQuestions(ctx, id)
	return out, questions, err
}

// Due trả lịch ôn hôm nay và nội dung các thẻ của phiên đầu tiên.
func (s *Service) Due(ctx context.Context, userID uuid.UUID, zone *time.Location) (learning.ReviewPlan, Content, error) {
	plan, err := s.study.Reviews(ctx, userID, zone, lang)
	if err != nil {
		return plan, Content{}, err
	}
	var ids []uuid.UUID
	for _, card := range plan.Session() {
		ids = append(ids, card.ItemID)
	}
	items, err := s.catalog.ItemsByID(ctx, lang, ids)
	if err != nil {
		return plan, Content{}, err
	}
	out, err := s.load(ctx, items)
	return plan, out, err
}
