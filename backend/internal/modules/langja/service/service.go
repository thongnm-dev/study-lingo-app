// Package service đọc lộ trình và bài học tiếng Nhật.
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
	"github.com/thongnm-dev/study-lingo-app/backend/internal/modules/langja/repository"
	"github.com/thongnm-dev/study-lingo-app/backend/internal/modules/langja/strokes"
	"github.com/thongnm-dev/study-lingo-app/backend/internal/modules/learning"
)

const (
	lang        = "ja"
	kindStage   = "ja_stage"
	kindLesson  = "ja_lesson"
	kindKana    = "ja_kana"
	kindKanji   = "ja_kanji"
	kindVocab   = "ja_vocab"
	kindGrammar = "ja_grammar"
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
	ScriptCards(ctx context.Context, userID uuid.UUID, lang string, items []uuid.UUID) (map[uuid.UUID]learning.ScriptCards, error)
	ScriptReviews(ctx context.Context, userID uuid.UUID, zone *time.Location, lang string) (learning.ReviewPlan, error)
	Waive(ctx context.Context, userID uuid.UUID, zone *time.Location, lang string, w learning.Waiver) error
}

// Service là nghiệp vụ tiếng Nhật.
type Service struct {
	q       *repository.Queries
	catalog Catalog
	study   Study
	strokes strokes.Data
}

// New tạo Service.
func New(pool *pgxpool.Pool, catalog Catalog, study Study) (*Service, error) {
	data, err := strokes.Load()
	if err != nil {
		return nil, err
	}
	return &Service{q: repository.New(pool), catalog: catalog, study: study, strokes: data}, nil
}

// Stage là một chặng và các bài theo thứ tự nên học. Kana cho biết đây là chặng học bảng chữ.
type Stage struct {
	ID      uuid.UUID
	Kana    bool
	Lessons []Lesson
}

// Lesson là một bài trong chặng. Track là tuyến học, ví dụ script hoặc grammar.
type Lesson struct {
	ID    uuid.UUID
	Track string
}

// Roadmap trả các chặng của cấp đang học.
func (s *Service) Roadmap(ctx context.Context, userID uuid.UUID) (learning.Path, []Stage, error) {
	path, err := s.study.Path(ctx, userID, lang)
	if err != nil {
		return path, nil, err
	}
	ids := slices.Collect(maps.Keys(path.Units))
	rows, err := s.q.ListStages(ctx, ids)
	if err != nil {
		return path, nil, fmt.Errorf("list stages: %w", err)
	}
	stages, index := make([]Stage, len(rows)), map[uuid.UUID]int{}
	for i, r := range rows {
		stages[i], index[r.UnitID] = Stage{ID: r.UnitID, Kana: r.IsKanaStage}, i
	}
	lessons, err := s.q.ListLessons(ctx, ids)
	if err != nil {
		return path, nil, fmt.Errorf("list lessons: %w", err)
	}
	for _, l := range lessons {
		if i, ok := index[l.StageID]; ok {
			stages[i].Lessons = append(stages[i].Lessons, Lesson{ID: l.UnitID, Track: l.Track})
		}
	}
	return path, stages, nil
}

// Kana là một chữ Hiragana hoặc Katakana. Audio rỗng nghĩa là chưa có bản thu.
type Kana struct {
	ID     uuid.UUID `json:"id"`
	Script string    `json:"script"`
	Symbol string    `json:"symbol"`
	Romaji string    `json:"romaji"`
	// Group là basic, voiced, combo hoặc loanword. Row và Column là vị trí trên bảng.
	Group      string `json:"group"`
	Row        string `json:"row"`
	Column     string `json:"column"`
	MnemonicVi string `json:"mnemonicVi"`
	Audio      string `json:"audio"`
}

// Kanji là một chữ Kanji.
type Kanji struct {
	ID          uuid.UUID `json:"id"`
	Symbol      string    `json:"symbol"`
	Vi          string    `json:"vi"`
	HanViet     string    `json:"hanViet"`
	Radical     string    `json:"radical"`
	StrokeCount int16     `json:"strokeCount"`
	On          []string  `json:"on"`
	Kun         []string  `json:"kun"`
}

// Vocab là một từ. PitchAccent nil nghĩa là chưa ghi trọng âm.
type Vocab struct {
	ID          uuid.UUID         `json:"id"`
	Written     string            `json:"written"`
	Kana        string            `json:"kana"`
	POS         string            `json:"pos"`
	PitchAccent *int16            `json:"pitchAccent"`
	HanViet     string            `json:"hanViet"`
	Vi          string            `json:"vi"`
	Audio       string            `json:"audio"`
	Examples    []content.Example `json:"examples"`
}

// Grammar là một mẫu câu.
type Grammar struct {
	ID            uuid.UUID         `json:"id"`
	Pattern       string            `json:"pattern"`
	Vi            string            `json:"vi"`
	Connection    json.RawMessage   `json:"connection"`
	Politeness    string            `json:"politeness"`
	ExplanationVi string            `json:"explanationVi"`
	Examples      []content.Example `json:"examples"`
	Mistakes      json.RawMessage   `json:"mistakes"`
}

// Content là phần kiến thức của một bài. Câu tiếng Nhật ghi furigana theo dạng {漢字|かんじ}.
type Content struct {
	Kana    []Kana    `json:"kana"`
	Kanji   []Kanji   `json:"kanji"`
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
	out := Content{Kana: []Kana{}, Kanji: []Kanji{}, Vocab: []Vocab{}, Grammar: []Grammar{}}
	ids := make([]uuid.UUID, len(items))
	for i, item := range items {
		ids[i] = item.ID
	}
	symbols, err := s.q.ListKana(ctx, ids)
	if err != nil {
		return out, fmt.Errorf("list kana: %w", err)
	}
	characters, err := s.q.ListKanji(ctx, ids)
	if err != nil {
		return out, fmt.Errorf("list kanji: %w", err)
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
	kana, kanji := map[uuid.UUID]repository.ListKanaRow{}, map[uuid.UUID]repository.ListKanjiRow{}
	vocab, grammar := map[uuid.UUID]repository.ListVocabRow{}, map[uuid.UUID]repository.ListGrammarRow{}
	for _, k := range symbols {
		kana[k.ItemID] = k
		if k.AudioID.Valid {
			recorded = append(recorded, k.AudioID.Bytes)
		}
	}
	for _, k := range characters {
		kanji[k.ItemID] = k
	}
	for _, v := range words {
		vocab[v.ItemID] = v
		if v.AudioID.Valid {
			recorded = append(recorded, v.AudioID.Bytes)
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
		if k, ok := kana[item.ID]; ok {
			out.Kana = append(out.Kana, Kana{
				ID: item.ID, Script: k.Script, Symbol: k.Symbol, Romaji: k.Romaji, Group: k.GroupKind, Row: k.RowKey, Column: k.ColumnKey,
				MnemonicVi: k.MnemonicVi.String, Audio: sounds[k.AudioID.Bytes],
			})
		}
		if k, ok := kanji[item.ID]; ok {
			out.Kanji = append(out.Kanji, Kanji{
				ID: item.ID, Symbol: k.Symbol, Vi: k.MeaningVi, HanViet: k.HanViet, Radical: k.Radical, StrokeCount: k.StrokeCount,
				On: k.OnReadings, Kun: k.KunReadings,
			})
		}
		if v, ok := vocab[item.ID]; ok {
			word := Vocab{
				ID: item.ID, Written: v.Written, Kana: v.Kana, POS: v.PartOfSpeech, HanViet: v.HanViet.String, Vi: v.MeaningVi,
				Audio: sounds[v.AudioID.Bytes], Examples: item.Examples,
			}
			if v.PitchAccent.Valid {
				word.PitchAccent = &v.PitchAccent.Int16
			}
			out.Vocab = append(out.Vocab, word)
		}
		if g, ok := grammar[item.ID]; ok {
			out.Grammar = append(out.Grammar, Grammar{
				ID: item.ID, Pattern: g.Pattern, Vi: g.MeaningVi, Connection: g.Connection, Politeness: g.Politeness,
				ExplanationVi: g.ExplanationVi, Examples: item.Examples, Mistakes: g.CommonMistakes,
			})
		}
	}
	return out, nil
}
