// Package service đọc lộ trình và bài khóa tiếng Trung.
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
	"github.com/thongnm-dev/study-lingo-app/backend/internal/modules/langzh/repository"
	"github.com/thongnm-dev/study-lingo-app/backend/internal/modules/learning"
)

const (
	lang         = "zh"
	kindTextUnit = "zh_text_unit"
	kindStep     = "zh_step"
	kindVocab    = "zh_vocab"
	kindGrammar  = "zh_grammar"
	kindHanzi    = "zh_hanzi"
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

// Service là nghiệp vụ tiếng Trung.
type Service struct {
	q       *repository.Queries
	catalog Catalog
	study   Study
}

// New tạo Service.
func New(pool *pgxpool.Pool, catalog Catalog, study Study) *Service {
	return &Service{q: repository.New(pool), catalog: catalog, study: study}
}

// TextUnit là một bài khóa và năm bước của nó.
type TextUnit struct {
	ID    uuid.UUID
	Steps []Step
}

// Step là một bước. Type là listen, words, patterns, hanzi hoặc retell.
type Step struct {
	ID   uuid.UUID
	Type string
}

// Roadmap trả các bài khóa của cấp đang học.
func (s *Service) Roadmap(ctx context.Context, userID uuid.UUID) (learning.Path, []TextUnit, error) {
	path, err := s.study.Path(ctx, userID, lang)
	if err != nil {
		return path, nil, err
	}
	ids := slices.Collect(maps.Keys(path.Units))
	rows, err := s.q.ListTextUnits(ctx, ids)
	if err != nil {
		return path, nil, fmt.Errorf("list text units: %w", err)
	}
	units, index := make([]TextUnit, len(rows)), map[uuid.UUID]int{}
	for i, id := range rows {
		units[i], index[id] = TextUnit{ID: id}, i
	}
	steps, err := s.q.ListSteps(ctx, ids)
	if err != nil {
		return path, nil, fmt.Errorf("list steps: %w", err)
	}
	for _, step := range steps {
		if i, ok := index[step.TextUnitID]; ok {
			units[i].Steps = append(units[i].Steps, Step{ID: step.UnitID, Type: step.StepType})
		}
	}
	return path, units, nil
}

// Line là một câu thoại. Audio rỗng nghĩa là chưa có bản thu.
type Line struct {
	Speaker string `json:"speaker"`
	Text    string `json:"text"`
	Pinyin  string `json:"pinyin"`
	Vi      string `json:"vi"`
	Audio   string `json:"audio"`
}

// Dialogue trả hội thoại của một bài khóa.
func (s *Service) Dialogue(ctx context.Context, textUnit uuid.UUID) ([]Line, error) {
	raw, err := s.q.GetDialogue(ctx, textUnit)
	if err != nil {
		return nil, fmt.Errorf("get dialogue: %w", err)
	}
	var lines []Line
	if err := json.Unmarshal(raw, &lines); err != nil {
		return nil, fmt.Errorf("decode dialogue: %w", err)
	}
	return lines, nil
}

// Vocab là một từ.
type Vocab struct {
	ID         uuid.UUID         `json:"id"`
	Simplified string            `json:"simplified"`
	Pinyin     string            `json:"pinyin"`
	HanViet    string            `json:"hanViet"`
	POS        string            `json:"pos"`
	Vi         string            `json:"vi"`
	Audio      string            `json:"audio"`
	Examples   []content.Example `json:"examples"`
}

// Grammar là một mẫu câu.
type Grammar struct {
	ID            uuid.UUID         `json:"id"`
	Pattern       string            `json:"pattern"`
	WordOrder     json.RawMessage   `json:"wordOrder"`
	ContrastVi    string            `json:"contrastVi"`
	ExplanationVi string            `json:"explanationVi"`
	Examples      []content.Example `json:"examples"`
	Mistakes      json.RawMessage   `json:"mistakes"`
}

// Hanzi là một Hán tự. Writable cho biết cấp này cần viết tay chữ đó.
type Hanzi struct {
	ID          uuid.UUID `json:"id"`
	Simplified  string    `json:"simplified"`
	Pinyin      string    `json:"pinyin"`
	HanViet     string    `json:"hanViet"`
	Vi          string    `json:"vi"`
	Radical     string    `json:"radical"`
	StrokeCount int16     `json:"strokeCount"`
	MnemonicVi  string    `json:"mnemonicVi"`
	Writable    bool      `json:"writable"`
}

// Content là phần kiến thức của một bước. Mỗi bước chỉ có loại kiến thức của nó.
type Content struct {
	Vocab   []Vocab   `json:"vocab"`
	Grammar []Grammar `json:"grammar"`
	Hanzi   []Hanzi   `json:"hanzi"`
}

// Step mở một bước để học.
func (s *Service) Step(ctx context.Context, userID, stepID uuid.UUID) (learning.Lesson, Content, error) {
	lesson, err := s.study.Lesson(ctx, userID, lang, kindStep, stepID)
	if err != nil {
		return lesson, Content{}, err
	}
	items, err := s.catalog.Items(ctx, stepID)
	if err != nil {
		return lesson, Content{}, err
	}
	out, err := s.load(ctx, items)
	return lesson, out, err
}

// load đọc phần riêng của các mục học, giữ nguyên thứ tự.
func (s *Service) load(ctx context.Context, items []content.Item) (Content, error) {
	out := Content{Vocab: []Vocab{}, Grammar: []Grammar{}, Hanzi: []Hanzi{}}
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
	characters, err := s.q.ListHanzi(ctx, ids)
	if err != nil {
		return out, fmt.Errorf("list hanzi: %w", err)
	}
	var recorded []uuid.UUID
	vocab, grammar, hanzi := map[uuid.UUID]repository.ListVocabRow{}, map[uuid.UUID]repository.ListGrammarRow{}, map[uuid.UUID]repository.ListHanziRow{}
	for _, v := range words {
		vocab[v.ItemID] = v
		if v.AudioID.Valid {
			recorded = append(recorded, v.AudioID.Bytes)
		}
	}
	for _, g := range points {
		grammar[g.ItemID] = g
	}
	for _, h := range characters {
		hanzi[h.ItemID] = h
	}
	sounds, err := s.catalog.Sounds(ctx, recorded)
	if err != nil {
		return out, err
	}
	for _, item := range items {
		if v, ok := vocab[item.ID]; ok {
			out.Vocab = append(out.Vocab, Vocab{
				ID: item.ID, Simplified: v.Simplified, Pinyin: v.Pinyin, HanViet: v.HanViet, POS: v.PartOfSpeech, Vi: v.MeaningVi,
				Audio: sounds[v.AudioID.Bytes], Examples: item.Examples,
			})
		}
		if g, ok := grammar[item.ID]; ok {
			out.Grammar = append(out.Grammar, Grammar{
				ID: item.ID, Pattern: g.Pattern, WordOrder: g.WordOrder, ContrastVi: g.ContrastVi.String,
				ExplanationVi: g.ExplanationVi, Examples: item.Examples, Mistakes: g.CommonMistakes,
			})
		}
		if h, ok := hanzi[item.ID]; ok {
			out.Hanzi = append(out.Hanzi, Hanzi{
				ID: item.ID, Simplified: h.Simplified, Pinyin: h.Pinyin, HanViet: h.HanViet, Vi: h.MeaningVi, Radical: h.Radical,
				StrokeCount: h.StrokeCount, MnemonicVi: h.MnemonicVi.String, Writable: h.Writable,
			})
		}
	}
	return out, nil
}
