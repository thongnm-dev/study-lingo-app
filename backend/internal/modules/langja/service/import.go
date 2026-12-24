package service

import (
	"context"
	"encoding/json"
	"fmt"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgtype"

	"github.com/thongnm-dev/study-lingo-app/backend/internal/lessonfile"
	"github.com/thongnm-dev/study-lingo-app/backend/internal/modules/content"
	"github.com/thongnm-dev/study-lingo-app/backend/internal/modules/langja/repository"
)

// ImportOutline ghi danh sách chặng của một cấp.
func ImportOutline(ctx context.Context, tx pgx.Tx, w *content.Writer, outline lessonfile.Outline) error {
	q := repository.New(tx)
	for i, g := range outline.Groups {
		id, err := w.SaveUnit(ctx, content.UnitInput{Kind: kindStage, Slug: g.Slug, TitleVi: g.TitleVI, IntroVi: g.GoalVI})
		if err != nil {
			return err
		}
		if err := q.SaveStage(ctx, repository.SaveStageParams{UnitID: id, Ordinal: int16(i + 1), IsKanaStage: g.Kana}); err != nil { //nolint:gosec // số chặng luôn nhỏ
			return fmt.Errorf("save stage %s: %w", g.Slug, err)
		}
	}
	return nil
}

// ImportLesson ghi một bài và trả mã của bài.
func ImportLesson(ctx context.Context, tx pgx.Tx, w *content.Writer, l lessonfile.JapaneseLesson) (uuid.UUID, error) {
	q := repository.New(tx)
	stage, err := w.Group(ctx, kindStage, l.Stage)
	if err != nil {
		return uuid.Nil, err
	}
	id, err := w.SaveUnit(ctx, content.UnitInput{
		Kind: kindLesson, Slug: l.Slug, TitleVi: l.TitleVI, IntroVi: l.GoalVI, Minutes: l.Minutes, PassRatio: content.PassRatio,
	})
	if err != nil {
		return id, err
	}
	err = q.SaveLesson(ctx, repository.SaveLessonParams{
		UnitID: id, StageID: stage, Track: l.Track, Ordinal: int16(l.Ordinal), //nolint:gosec // số bài luôn nhỏ
	})
	if err != nil {
		return id, fmt.Errorf("save lesson: %w", err)
	}
	for _, k := range l.Kana {
		item, err := w.SaveItem(ctx, id, kindKana, k.Slug, k.Symbol, nil)
		if err != nil {
			return id, err
		}
		err = q.SaveKana(ctx, repository.SaveKanaParams{
			ItemID: item, Script: k.Script, Symbol: k.Symbol, Romaji: k.Romaji, AudioID: w.Sound(k.Audio), MnemonicVi: optional(k.MnemonicVI),
		})
		if err != nil {
			return id, fmt.Errorf("save kana %s: %w", k.Slug, err)
		}
	}
	for _, k := range l.Kanji {
		item, err := w.SaveItem(ctx, id, kindKanji, k.Slug, k.Symbol, nil)
		if err != nil {
			return id, err
		}
		if err := saveKanji(ctx, q, item, k); err != nil {
			return id, fmt.Errorf("save kanji %s: %w", k.Slug, err)
		}
	}
	for _, v := range l.Vocab {
		item, err := w.SaveItem(ctx, id, kindVocab, v.Slug, v.Written, content.Examples(v.Examples))
		if err != nil {
			return id, err
		}
		params := repository.SaveVocabParams{
			ItemID: item, Written: v.Written, Kana: v.Kana, PartOfSpeech: v.POS, HanViet: optional(v.HanViet), MeaningVi: v.VI, AudioID: w.Sound(v.Audio),
		}
		if v.PitchAccent != nil {
			params.PitchAccent = pgtype.Int2{Int16: int16(*v.PitchAccent), Valid: true} //nolint:gosec // số phách luôn nhỏ
		}
		if err := q.SaveVocab(ctx, params); err != nil {
			return id, fmt.Errorf("save vocab %s: %w", v.Slug, err)
		}
	}
	for _, g := range l.Grammar {
		item, err := w.SaveItem(ctx, id, kindGrammar, g.Slug, g.Pattern, content.Examples(g.Examples))
		if err != nil {
			return id, err
		}
		connection, err := json.Marshal(g.Connection)
		if err != nil {
			return id, fmt.Errorf("encode connection: %w", err)
		}
		mistakes, err := json.Marshal(content.Mistakes(g.Mistakes))
		if err != nil {
			return id, fmt.Errorf("encode mistakes: %w", err)
		}
		err = q.SaveGrammar(ctx, repository.SaveGrammarParams{
			ItemID: item, Pattern: g.Pattern, MeaningVi: g.VI, Connection: connection, Politeness: g.Politeness,
			ExplanationVi: g.ExplanationVI, CommonMistakes: mistakes,
		})
		if err != nil {
			return id, fmt.Errorf("save grammar %s: %w", g.Slug, err)
		}
	}
	if err := w.SaveQuestions(ctx, id, "practice", l.Practice); err != nil {
		return id, err
	}
	return id, w.SaveQuestions(ctx, id, "quiz", l.Quiz)
}

func saveKanji(ctx context.Context, q *repository.Queries, item uuid.UUID, k lessonfile.JapaneseKanji) error {
	err := q.SaveKanji(ctx, repository.SaveKanjiParams{
		ItemID: item, Symbol: k.Symbol, MeaningVi: k.VI, HanViet: k.HanViet, Radical: k.Radical, StrokeCount: int16(k.StrokeCount), //nolint:gosec // số nét luôn nhỏ
	})
	if err != nil {
		return err
	}
	if err := q.ClearReadings(ctx, item); err != nil {
		return err
	}
	if err := q.AddReadings(ctx, repository.AddReadingsParams{KanjiID: item, Type: "on", Readings: k.On}); err != nil {
		return err
	}
	return q.AddReadings(ctx, repository.AddReadingsParams{KanjiID: item, Type: "kun", Readings: k.Kun})
}

func optional(s string) pgtype.Text { return pgtype.Text{String: s, Valid: s != ""} }
