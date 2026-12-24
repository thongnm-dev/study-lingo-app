package service

import (
	"context"
	"encoding/json"
	"fmt"
	"strings"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgtype"

	"github.com/thongnm-dev/study-lingo-app/backend/internal/lessonfile"
	"github.com/thongnm-dev/study-lingo-app/backend/internal/modules/content"
	"github.com/thongnm-dev/study-lingo-app/backend/internal/modules/langzh/repository"
)

var stepTitles = map[string]string{
	"listen": "Nghe hội thoại", "words": "Từ mới", "patterns": "Mẫu câu", "hanzi": "Hán tự", "retell": "Nói lại",
}

// LastStep trả slug của bước cuối trong một bài khóa. Học xong bước này là học xong bài khóa.
func LastStep(textUnitSlug string) string { return textUnitSlug + "-retell" }

// Import ghi một bài khóa cùng năm bước nối tiếp nhau, trả mã của bước đầu.
func Import(ctx context.Context, tx pgx.Tx, w *content.Writer, u lessonfile.ChineseUnit) (uuid.UUID, error) {
	q := repository.New(tx)
	unit, err := w.SaveUnit(ctx, content.UnitInput{Kind: kindTextUnit, Slug: u.Slug, TitleVi: u.TitleVI, IntroVi: u.GoalVI, Minutes: u.Minutes})
	if err != nil {
		return uuid.Nil, err
	}
	lines := make([]Line, len(u.Dialogue))
	for i, l := range u.Dialogue {
		lines[i] = Line{Speaker: l.Speaker, Text: l.Text, Pinyin: l.Pinyin, Vi: l.VI, Audio: w.SoundKey(l.Audio)}
	}
	dialogue, err := json.Marshal(lines)
	if err != nil {
		return uuid.Nil, fmt.Errorf("encode dialogue: %w", err)
	}
	if err := q.SaveTextUnit(ctx, repository.SaveTextUnitParams{UnitID: unit, Ordinal: int16(u.Ordinal), Dialogue: dialogue}); err != nil { //nolint:gosec // số bài luôn nhỏ
		return uuid.Nil, fmt.Errorf("save text unit: %w", err)
	}

	steps := make([]uuid.UUID, len(u.Steps))
	byType := map[string]uuid.UUID{}
	for i, s := range u.Steps {
		// Bước chỉ cần làm đủ câu, không cần đạt tỉ lệ, vì câu nào cũng có gợi ý.
		id, err := w.SaveUnit(ctx, content.UnitInput{
			Kind: kindStep, Slug: u.Slug + "-" + s.Type, TitleVi: stepTitles[s.Type], IntroVi: s.IntroVI, Minutes: s.Minutes,
		})
		if err != nil {
			return uuid.Nil, err
		}
		err = q.SaveStep(ctx, repository.SaveStepParams{UnitID: id, TextUnitID: unit, StepType: s.Type, Ordinal: int16(i + 1)}) //nolint:gosec // luôn là năm bước
		if err != nil {
			return uuid.Nil, fmt.Errorf("save step %s: %w", s.Type, err)
		}
		if i > 0 {
			if err := w.SetRequires(ctx, id, steps[i-1:i]); err != nil {
				return uuid.Nil, err
			}
		}
		steps[i], byType[s.Type] = id, id
	}
	if err := saveVocab(ctx, q, w, byType["words"], u.Vocab); err != nil {
		return uuid.Nil, err
	}
	if err := saveGrammar(ctx, q, w, byType["patterns"], u.Grammar); err != nil {
		return uuid.Nil, err
	}
	if err := saveHanzi(ctx, q, w, byType["hanzi"], u.Hanzi); err != nil {
		return uuid.Nil, err
	}
	for i, s := range u.Steps {
		if err := w.SaveQuestions(ctx, steps[i], "practice", s.Questions); err != nil {
			return uuid.Nil, err
		}
	}
	return steps[0], nil
}

func examples(list []lessonfile.ChineseExample) []content.ExampleInput {
	out := make([]content.ExampleInput, len(list))
	for i, e := range list {
		out[i] = content.ExampleInput{Text: e.Text, Pinyin: e.Pinyin, Vi: e.VI, Audio: e.Audio}
	}
	return out
}

func saveVocab(ctx context.Context, q *repository.Queries, w *content.Writer, step uuid.UUID, list []lessonfile.ChineseVocab) error {
	for _, v := range list {
		item, err := w.SaveItem(ctx, step, kindVocab, v.Slug, v.Simplified, examples(v.Examples))
		if err != nil {
			return err
		}
		err = q.SaveVocab(ctx, repository.SaveVocabParams{
			ItemID: item, Simplified: v.Simplified, Pinyin: v.Pinyin, HanViet: v.HanViet, PartOfSpeech: v.POS, MeaningVi: v.VI, AudioID: w.Sound(v.Audio),
		})
		if err != nil {
			return fmt.Errorf("save vocab %s: %w", v.Slug, err)
		}
	}
	return nil
}

func saveGrammar(ctx context.Context, q *repository.Queries, w *content.Writer, step uuid.UUID, list []lessonfile.ChineseGrammar) error {
	for _, g := range list {
		item, err := w.SaveItem(ctx, step, kindGrammar, g.Slug, g.Pattern, examples(g.Examples))
		if err != nil {
			return err
		}
		order, err := json.Marshal(g.WordOrder)
		if err != nil {
			return fmt.Errorf("encode word order: %w", err)
		}
		mistakes, err := json.Marshal(content.Mistakes(g.Mistakes))
		if err != nil {
			return fmt.Errorf("encode mistakes: %w", err)
		}
		err = q.SaveGrammar(ctx, repository.SaveGrammarParams{
			ItemID: item, Pattern: g.Pattern, WordOrder: order, ContrastVi: optional(g.ContrastVI), ExplanationVi: g.ExplanationVI, CommonMistakes: mistakes,
		})
		if err != nil {
			return fmt.Errorf("save grammar %s: %w", g.Slug, err)
		}
	}
	return nil
}

func saveHanzi(ctx context.Context, q *repository.Queries, w *content.Writer, step uuid.UUID, list []lessonfile.ChineseHanzi) error {
	for _, h := range list {
		item, err := w.SaveItem(ctx, step, kindHanzi, h.Slug, h.Simplified, nil)
		if err != nil {
			return err
		}
		err = q.SaveHanzi(ctx, repository.SaveHanziParams{
			ItemID: item, Simplified: h.Simplified, MeaningVi: h.VI, Radical: h.Radical, StrokeCount: int16(h.StrokeCount), MnemonicVi: optional(h.MnemonicVI), //nolint:gosec // số nét luôn nhỏ
		})
		if err != nil {
			return fmt.Errorf("save hanzi %s: %w", h.Slug, err)
		}
		if err := q.ClearHanziDetails(ctx, item); err != nil {
			return fmt.Errorf("clear hanzi %s: %w", h.Slug, err)
		}
		if err := q.AddReading(ctx, repository.AddReadingParams{HanziID: item, Pinyin: h.Pinyin, Tone: tone(h.Pinyin), HanViet: h.HanViet}); err != nil {
			return fmt.Errorf("add reading of %s: %w", h.Slug, err)
		}
		if err := q.AddRequirements(ctx, repository.AddRequirementsParams{HanziID: item, LevelID: w.Level(), Skills: h.Skills}); err != nil {
			return fmt.Errorf("add requirements of %s: %w", h.Slug, err)
		}
	}
	return nil
}

// tone đọc thanh từ dấu của một âm tiết Pinyin. Không có dấu là thanh nhẹ, ghi là 5.
func tone(syllable string) int16 {
	for i, marks := range []string{"āēīōūǖ", "áéíóúǘ", "ǎěǐǒǔǚ", "àèìòùǜ"} {
		if strings.ContainsAny(strings.ToLower(syllable), marks) {
			return int16(i + 1) //nolint:gosec // chỉ có bốn thanh
		}
	}
	return 5
}

func optional(s string) pgtype.Text { return pgtype.Text{String: s, Valid: s != ""} }
