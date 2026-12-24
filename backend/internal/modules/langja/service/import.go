package service

import (
	"context"
	"encoding/json"
	"errors"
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
		if err := linkKana(ctx, q, w, id, k, l.Status); err != nil {
			return id, err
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

// linkKana đặt một chữ của bảng Kana vào bài. Bảng luôn hiện với mọi người học, nên bài nháp không được sửa chữ trên bảng.
func linkKana(ctx context.Context, q *repository.Queries, w *content.Writer, unit uuid.UUID, k lessonfile.JapaneseKana, status string) error {
	row, err := q.FindKana(ctx, k.Symbol)
	if errors.Is(err, pgx.ErrNoRows) {
		return fmt.Errorf("kana %s: chữ không có trong bảng Kana", k.Symbol)
	}
	if err != nil {
		return fmt.Errorf("find kana %s: %w", k.Slug, err)
	}
	if row.Script != k.Script || row.Romaji != k.Romaji {
		return fmt.Errorf("kana %s: bảng Kana ghi %s, đọc là %s", k.Symbol, row.Script, row.Romaji)
	}
	if err := w.LinkItem(ctx, unit, row.ItemID, k.Slug); err != nil {
		return err
	}
	if status != content.Published {
		return nil
	}
	err = q.DescribeKana(ctx, repository.DescribeKanaParams{ItemID: row.ItemID, AudioID: w.Sound(k.Audio), MnemonicVi: optional(k.MnemonicVI)})
	if err != nil {
		return fmt.Errorf("describe kana %s: %w", k.Slug, err)
	}
	return nil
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
