package service

import (
	"cmp"
	"context"
	"fmt"
	"math/rand/v2"
	"slices"
	"strings"
	"time"

	"github.com/google/uuid"

	"github.com/thongnm-dev/study-lingo-app/backend/internal/modules/content"
	"github.com/thongnm-dev/study-lingo-app/backend/internal/modules/langja/strokes"
	"github.com/thongnm-dev/study-lingo-app/backend/internal/modules/learning"
)

const (
	basicKana = "basic"
	// maxWords là số từ ví dụ tối đa của một chữ.
	maxWords = 4
	// optionCount là số lựa chọn của câu đọc chữ.
	optionCount = 4
	// testPerScript là số chữ mỗi bảng trong bài kiểm tra Kana, testPass là số câu đúng cần đạt.
	testPerScript, testPass = 10, 18
)

// Character là phần ôn và từ ví dụ của một chữ.
type Character struct {
	Cards learning.ScriptCards
	Words []Vocab
}

// KanaChart là cả hai bảng Kana theo thứ tự trên bảng.
type KanaChart struct {
	Kana []Kana
	// Details là phần ôn và từ ví dụ theo mã chữ.
	Details map[uuid.UUID]Character
}

// kanaTable đọc mọi chữ Kana, gồm cả âm ghép.
func (s *Service) kanaTable(ctx context.Context) ([]Kana, error) {
	ids, err := s.q.ListKanaIDs(ctx)
	if err != nil {
		return nil, fmt.Errorf("list kana ids: %w", err)
	}
	items, err := s.catalog.ItemsByID(ctx, lang, ids)
	if err != nil {
		return nil, err
	}
	all, err := s.load(ctx, items)
	return all.Kana, err
}

// KanaChart trả hai bảng Kana kèm mức nhớ và từ ví dụ ở cấp đang học.
func (s *Service) KanaChart(ctx context.Context, userID uuid.UUID) (KanaChart, error) {
	lib, err := s.Vocabulary(ctx, userID)
	if err != nil {
		return KanaChart{}, err
	}
	table, err := s.kanaTable(ctx)
	if err != nil {
		return KanaChart{}, err
	}
	ids := make([]uuid.UUID, len(table))
	for i, k := range table {
		ids[i] = k.ID
	}
	cards, err := s.study.ScriptCards(ctx, userID, lang, ids)
	if err != nil {
		return KanaChart{}, err
	}
	out := KanaChart{Kana: table, Details: make(map[uuid.UUID]Character, len(table))}
	for _, k := range table {
		out.Details[k.ID] = Character{Cards: cards[k.ID], Words: words(lib.Vocab, func(v Vocab) bool { return hasSound(v.Kana, k.Symbol) })}
	}
	return out, nil
}

// hasSound cho biết từ có âm của chữ. し trong しゃ là một phần của âm ghép nên không tính.
func hasSound(word, symbol string) bool {
	for i := 0; ; {
		at := strings.Index(word[i:], symbol)
		if at < 0 {
			return false
		}
		i += at + len(symbol)
		if !strings.ContainsAny(firstRune(word[i:]), "ゃゅょャュョァィゥェォ") {
			return true
		}
	}
}

func firstRune(s string) string {
	for _, r := range s {
		return string(r)
	}
	return ""
}

func words(all []Vocab, match func(Vocab) bool) []Vocab {
	out := []Vocab{}
	for _, v := range all {
		if len(out) < maxWords && match(v) {
			out = append(out, v)
		}
	}
	return out
}

// KanjiList là Kanji của cấp đang học theo thứ tự lộ trình. Details là phần ôn và từ ví dụ theo mã chữ.
type KanjiList struct {
	Library
	Details map[uuid.UUID]Character
}

// KanjiList trả Kanji của cấp đang học, lấy từ các bài trên lộ trình.
func (s *Service) KanjiList(ctx context.Context, userID uuid.UUID) (KanjiList, error) {
	lib, err := s.library(ctx, userID, func(all []content.Item) []content.Item {
		return slices.DeleteFunc(all, func(item content.Item) bool { return item.Kind != kindKanji && item.Kind != kindVocab })
	})
	if err != nil {
		return KanjiList{}, err
	}
	ids := make([]uuid.UUID, len(lib.Kanji))
	for i, k := range lib.Kanji {
		ids[i] = k.ID
	}
	cards, err := s.study.ScriptCards(ctx, userID, lang, ids)
	if err != nil {
		return KanjiList{}, err
	}
	out := KanjiList{Library: lib, Details: make(map[uuid.UUID]Character, len(lib.Kanji))}
	for _, k := range lib.Kanji {
		out.Details[k.ID] = Character{Cards: cards[k.ID], Words: words(lib.Vocab, func(v Vocab) bool { return strings.Contains(v.Written, k.Symbol) })}
	}
	return out, nil
}

// Strokes trả dữ liệu nét của các chữ, kèm mẫu của chữ dễ nhầm để chấm.
func (s *Service) Strokes(symbols []string) strokes.Data { return s.strokes.Pick(symbols) }

// Reading là câu hỏi đọc một chữ: Kana hỏi romaji, Kanji hỏi âm Hán Việt và nghĩa.
type Reading struct {
	Options []string `json:"options"`
	Answer  string   `json:"answer"`
}

// kanaReading chọn đáp án nhiễu, ưu tiên chữ dễ nhầm rồi tới chữ cùng hàng, cùng cột trong cùng bảng.
func (s *Service) kanaReading(k Kana, table []Kana) Reading {
	near := func(o Kana) int {
		switch {
		case slices.Contains(s.strokes.Rivals[k.Symbol], o.Symbol):
			return 0
		case o.Row == k.Row || o.Column == k.Column:
			return 1
		}
		return 2
	}
	var others []Kana
	for _, o := range table {
		if o.Script == k.Script && o.Group == k.Group {
			others = append(others, o)
		}
	}
	rand.Shuffle(len(others), func(i, j int) { others[i], others[j] = others[j], others[i] })
	slices.SortStableFunc(others, func(a, b Kana) int { return cmp.Compare(near(a), near(b)) })
	labels := make([]string, len(others))
	for i, o := range others {
		labels[i] = o.Romaji
	}
	return newReading(k.Romaji, labels)
}

func kanjiLabel(k Kanji) string { return k.HanViet + ": " + k.Vi }

func kanjiReading(k Kanji, all []Kanji) Reading {
	labels := make([]string, len(all))
	for i, o := range all {
		labels[i] = kanjiLabel(o)
	}
	rand.Shuffle(len(labels), func(i, j int) { labels[i], labels[j] = labels[j], labels[i] })
	return newReading(kanjiLabel(k), labels)
}

func newReading(answer string, others []string) Reading {
	options := []string{answer}
	for _, o := range others {
		if len(options) < optionCount && !slices.Contains(options, o) {
			options = append(options, o)
		}
	}
	rand.Shuffle(len(options), func(i, j int) { options[i], options[j] = options[j], options[i] })
	return Reading{Options: options, Answer: answer}
}

// ScriptCard là một thẻ đọc hoặc viết tới hạn. Chỉ một trong Kana và Kanji khác nil.
type ScriptCard struct {
	Due     learning.DueView
	Kana    *Kana
	Kanji   *Kanji
	Reading *Reading
}

// ScriptDue là lịch ôn chữ hôm nay. Counts là số chữ tới hạn theo hiragana, katakana và kanji.
type ScriptDue struct {
	Plan   learning.ReviewPlan
	Counts map[string]int
	Cards  []ScriptCard
}

// ScriptDue trả lịch ôn chữ và các thẻ của phiên đầu tiên.
func (s *Service) ScriptDue(ctx context.Context, userID uuid.UUID, zone *time.Location) (ScriptDue, error) {
	out := ScriptDue{Counts: map[string]int{"hiragana": 0, "katakana": 0, "kanji": 0}, Cards: []ScriptCard{}}
	var err error
	if out.Plan, err = s.study.ScriptReviews(ctx, userID, zone, lang); err != nil || len(out.Plan.Due) == 0 {
		return out, err
	}
	var ids []uuid.UUID
	for _, card := range out.Plan.Due {
		if !slices.Contains(ids, card.ItemID) {
			ids = append(ids, card.ItemID)
		}
	}
	items, err := s.catalog.ItemsByID(ctx, lang, ids)
	if err != nil {
		return out, err
	}
	due, err := s.load(ctx, items)
	if err != nil {
		return out, err
	}
	table, err := s.kanaTable(ctx)
	if err != nil {
		return out, err
	}
	level, err := s.library(ctx, userID, only(kindKanji))
	if err != nil {
		return out, err
	}
	for _, k := range due.Kana {
		out.Counts[k.Script]++
	}
	out.Counts["kanji"] = len(due.Kanji)
	for _, c := range out.Plan.Session() {
		card := ScriptCard{Due: learning.NewDueView(c)}
		if i := slices.IndexFunc(due.Kana, func(k Kana) bool { return k.ID == c.ItemID }); i >= 0 {
			card.Kana = &due.Kana[i]
		}
		if i := slices.IndexFunc(due.Kanji, func(k Kanji) bool { return k.ID == c.ItemID }); i >= 0 {
			card.Kanji = &due.Kanji[i]
		}
		if c.Kind == learning.ReadCard {
			var reading Reading
			if card.Kana != nil {
				reading = s.kanaReading(*card.Kana, table)
			} else {
				reading = kanjiReading(*card.Kanji, level.Kanji)
			}
			card.Reading = &reading
		}
		out.Cards = append(out.Cards, card)
	}
	return out, nil
}

// TestQuestion là một câu trong bài kiểm tra Kana.
type TestQuestion struct {
	ItemID  uuid.UUID `json:"itemId"`
	Script  string    `json:"script"`
	Symbol  string    `json:"symbol"`
	Options []string  `json:"options"`
}

// KanaTest ra đề kiểm tra: mười chữ cơ bản mỗi bảng, chọn ngẫu nhiên.
func (s *Service) KanaTest(ctx context.Context, userID uuid.UUID) ([]TestQuestion, error) {
	if _, err := s.study.Path(ctx, userID, lang); err != nil {
		return nil, err
	}
	table, err := s.kanaTable(ctx)
	if err != nil {
		return nil, err
	}
	var test []TestQuestion
	for _, script := range []string{"hiragana", "katakana"} {
		pool := basics(table, script)
		rand.Shuffle(len(pool), func(i, j int) { pool[i], pool[j] = pool[j], pool[i] })
		for _, k := range pool[:testPerScript] {
			test = append(test, TestQuestion{ItemID: k.ID, Script: script, Symbol: k.Symbol, Options: s.kanaReading(k, table).Options})
		}
	}
	return test, nil
}

func basics(table []Kana, script string) []Kana {
	var out []Kana
	for _, k := range table {
		if k.Group == basicKana && k.Script == script {
			out = append(out, k)
		}
	}
	return out
}

// TestAnswer là một câu trả lời trong bài kiểm tra Kana.
type TestAnswer struct {
	ItemID uuid.UUID `json:"itemId"`
	Romaji string    `json:"romaji"`
}

// SubmitKanaTest chấm bài kiểm tra. Đạt thì các bài của chặng Kana được tính là đã xong và chữ cơ bản vào lịch ôn đọc.
func (s *Service) SubmitKanaTest(ctx context.Context, userID uuid.UUID, zone *time.Location, id uuid.UUID, answers []TestAnswer) (learning.Waiver, error) {
	w := learning.Waiver{Attempt: learning.Attempt{ID: id}, Total: 2 * testPerScript}
	_, stages, err := s.Roadmap(ctx, userID)
	if err != nil {
		return w, err
	}
	table, err := s.kanaTable(ctx)
	if err != nil {
		return w, err
	}
	given := map[uuid.UUID]string{}
	for _, a := range answers {
		given[a.ItemID] = a.Romaji
	}
	for _, script := range []string{"hiragana", "katakana"} {
		answered := 0
		for _, k := range basics(table, script) {
			w.Read = append(w.Read, k.ID)
			romaji, ok := given[k.ID]
			if !ok {
				continue
			}
			answered++
			if romaji == k.Romaji {
				w.Correct++
			}
		}
		if answered != testPerScript {
			return w, learning.ErrBadAnswer
		}
	}
	w.Passed = w.Correct >= testPass
	for _, stage := range stages {
		for _, l := range stage.Lessons {
			if stage.Kana {
				w.Units = append(w.Units, l.ID)
			}
		}
	}
	return w, s.study.Waive(ctx, userID, zone, lang, w)
}
