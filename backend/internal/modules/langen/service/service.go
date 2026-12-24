// Package service đọc lộ trình và bài học tiếng Anh.
package service

import (
	"context"
	"encoding/json"
	"fmt"
	"maps"
	"slices"
	"time"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5/pgxpool"

	"github.com/thongnm-dev/study-lingo-app/backend/internal/modules/content"
	"github.com/thongnm-dev/study-lingo-app/backend/internal/modules/langen/repository"
	"github.com/thongnm-dev/study-lingo-app/backend/internal/modules/learning"
)

const (
	lang        = "en"
	kindChapter = "en_chapter"
	kindLesson  = "en_lesson"
	kindVocab   = "en_vocab"
	kindGrammar = "en_grammar"
)

// Catalog là phần nội dung chung mà module cần.
type Catalog interface {
	Items(ctx context.Context, units ...uuid.UUID) ([]content.Item, error)
	ItemsByID(ctx context.Context, lang string, ids []uuid.UUID) ([]content.Item, error)
	ItemQuestions(ctx context.Context, item uuid.UUID) ([]content.Question, error)
	Sounds(ctx context.Context, ids []uuid.UUID) (map[uuid.UUID]string, error)
}

// Study là phần tiến độ mà module cần.
type Study interface {
	Path(ctx context.Context, userID uuid.UUID, lang string) (learning.Path, error)
	Lesson(ctx context.Context, userID uuid.UUID, lang, kind string, unitID uuid.UUID) (learning.Lesson, error)
	Cards(ctx context.Context, userID uuid.UUID, lang string, items []uuid.UUID) (map[uuid.UUID]learning.Card, error)
	Reviews(ctx context.Context, userID uuid.UUID, zone *time.Location, lang string) (learning.ReviewPlan, error)
}

// Service là nghiệp vụ tiếng Anh.
type Service struct {
	q       *repository.Queries
	catalog Catalog
	study   Study
}

// New tạo Service.
func New(pool *pgxpool.Pool, catalog Catalog, study Study) *Service {
	return &Service{q: repository.New(pool), catalog: catalog, study: study}
}

// Chapter là một chương và các bài theo thứ tự.
type Chapter struct {
	ID      uuid.UUID
	Lessons []Lesson
}

// Lesson là một bài trong chương. Type là loại bài, ví dụ grammar hoặc listening.
type Lesson struct {
	ID   uuid.UUID
	Type string
}

// Roadmap trả các chương của cấp đang học.
func (s *Service) Roadmap(ctx context.Context, userID uuid.UUID) (learning.Path, []Chapter, error) {
	path, err := s.study.Path(ctx, userID, lang)
	if err != nil {
		return path, nil, err
	}
	ids := slices.Collect(maps.Keys(path.Units))
	rows, err := s.q.ListChapters(ctx, ids)
	if err != nil {
		return path, nil, fmt.Errorf("list chapters: %w", err)
	}
	chapters, index := make([]Chapter, len(rows)), map[uuid.UUID]int{}
	for i, id := range rows {
		chapters[i], index[id] = Chapter{ID: id}, i
	}
	lessons, err := s.q.ListLessons(ctx, ids)
	if err != nil {
		return path, nil, fmt.Errorf("list lessons: %w", err)
	}
	for _, l := range lessons {
		if i, ok := index[l.ChapterID]; ok {
			chapters[i].Lessons = append(chapters[i].Lessons, Lesson{ID: l.UnitID, Type: l.LessonType})
		}
	}
	return path, chapters, nil
}

// Vocab là một từ. Audio rỗng nghĩa là chưa có bản thu.
type Vocab struct {
	ID       uuid.UUID         `json:"id"`
	Headword string            `json:"headword"`
	POS      string            `json:"pos"`
	IPAUS    string            `json:"ipaUs"`
	IPAUK    string            `json:"ipaUk"`
	Vi       string            `json:"vi"`
	Audio    string            `json:"audio"`
	Examples []content.Example `json:"examples"`
}

// Grammar là một điểm ngữ pháp.
type Grammar struct {
	ID            uuid.UUID         `json:"id"`
	TitleVi       string            `json:"titleVi"`
	Formula       json.RawMessage   `json:"formula"`
	UsageVi       string            `json:"usageVi"`
	ExplanationVi string            `json:"explanationVi"`
	Examples      []content.Example `json:"examples"`
	Mistakes      json.RawMessage   `json:"mistakes"`
}

// Content là phần kiến thức của một bài.
type Content struct {
	Vocab   []Vocab   `json:"vocab"`
	Grammar []Grammar `json:"grammar"`
}

// Lesson mở một bài để học.
func (s *Service) Lesson(ctx context.Context, userID, unitID uuid.UUID) (learning.Lesson, Content, error) {
	lesson, err := s.study.Lesson(ctx, userID, lang, kindLesson, unitID)
	if err != nil {
		return lesson, Content{}, err
	}
	items, err := s.catalog.Items(ctx, unitID)
	if err != nil {
		return lesson, Content{}, err
	}
	out, err := s.load(ctx, items)
	return lesson, out, err
}

// load đọc phần riêng của các mục học, giữ nguyên thứ tự.
func (s *Service) load(ctx context.Context, items []content.Item) (Content, error) {
	out := Content{Vocab: []Vocab{}, Grammar: []Grammar{}}
	ids := make([]uuid.UUID, len(items))
	for i, item := range items {
		ids[i] = item.ID
	}
	words, err := s.q.ListVocab(ctx, ids)
	if err != nil {
		return out, fmt.Errorf("list vocab: %w", err)
	}
	points, err := s.q.ListGrammar(ctx, ids)
	if err != nil {
		return out, fmt.Errorf("list grammar: %w", err)
	}
	var recorded []uuid.UUID
	vocab, grammar := map[uuid.UUID]repository.ListVocabRow{}, map[uuid.UUID]repository.ListGrammarRow{}
	for _, v := range words {
		vocab[v.ItemID] = v
		if v.AudioUsID.Valid {
			recorded = append(recorded, v.AudioUsID.Bytes)
		}
	}
	for _, g := range points {
		grammar[g.ItemID] = g
	}
	sounds, err := s.catalog.Sounds(ctx, recorded)
	if err != nil {
		return out, err
	}
	for _, item := range items {
		if v, ok := vocab[item.ID]; ok {
			out.Vocab = append(out.Vocab, Vocab{
				ID: item.ID, Headword: v.Headword, POS: v.PartOfSpeech, IPAUS: v.IpaUs, IPAUK: v.IpaUk.String, Vi: v.MeaningVi,
				Audio: sounds[v.AudioUsID.Bytes], Examples: item.Examples,
			})
		}
		if g, ok := grammar[item.ID]; ok {
			out.Grammar = append(out.Grammar, Grammar{
				ID: item.ID, TitleVi: item.Label, Formula: g.Formula, UsageVi: g.UsageVi, ExplanationVi: g.ExplanationVi,
				Examples: item.Examples, Mistakes: g.CommonMistakes,
			})
		}
	}
	return out, nil
}
