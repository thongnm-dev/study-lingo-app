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
	"github.com/thongnm-dev/study-lingo-app/backend/internal/modules/langen/repository"
)

// ImportOutline ghi danh sách chương của một cấp.
func ImportOutline(ctx context.Context, tx pgx.Tx, w *content.Writer, outline lessonfile.Outline) error {
	q := repository.New(tx)
	for i, g := range outline.Groups {
		id, err := w.SaveUnit(ctx, content.UnitInput{Kind: kindChapter, Slug: g.Slug, TitleVi: g.TitleVI, IntroVi: g.GoalVI})
		if err != nil {
			return err
		}
		if err := q.SaveChapter(ctx, repository.SaveChapterParams{UnitID: id, Ordinal: int16(i + 1)}); err != nil { //nolint:gosec // số chương luôn nhỏ
			return fmt.Errorf("save chapter %s: %w", g.Slug, err)
		}
	}
	return nil
}

// ImportLesson ghi một bài và trả mã của bài.
func ImportLesson(ctx context.Context, tx pgx.Tx, w *content.Writer, l lessonfile.EnglishLesson) (uuid.UUID, error) {
	q := repository.New(tx)
	chapter, err := w.Group(ctx, kindChapter, l.Chapter)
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
		UnitID: id, ChapterID: chapter, Ordinal: int16(l.Ordinal), LessonType: l.LessonType, //nolint:gosec // số bài luôn nhỏ
	})
	if err != nil {
		return id, fmt.Errorf("save lesson: %w", err)
	}
	for _, v := range l.Vocab {
		item, err := w.SaveItem(ctx, id, kindVocab, v.Slug, v.Headword, content.Examples(v.Examples))
		if err != nil {
			return id, err
		}
		err = q.SaveVocab(ctx, repository.SaveVocabParams{
			ItemID: item, Headword: v.Headword, PartOfSpeech: v.POS, IpaUs: v.IPAUS, IpaUk: pgtype.Text{String: v.IPAUK, Valid: v.IPAUK != ""},
			MeaningVi: v.VI, AudioUsID: w.Sound(v.Audio),
		})
		if err != nil {
			return id, fmt.Errorf("save vocab %s: %w", v.Slug, err)
		}
	}
	for _, g := range l.Grammar {
		item, err := w.SaveItem(ctx, id, kindGrammar, g.Slug, g.TitleVI, content.Examples(g.Examples))
		if err != nil {
			return id, err
		}
		formula, err := json.Marshal(g.Formula)
		if err != nil {
			return id, fmt.Errorf("encode formula: %w", err)
		}
		mistakes, err := json.Marshal(content.Mistakes(g.Mistakes))
		if err != nil {
			return id, fmt.Errorf("encode mistakes: %w", err)
		}
		err = q.SaveGrammar(ctx, repository.SaveGrammarParams{
			ItemID: item, Category: g.Category, Formula: formula, UsageVi: g.UsageVI, ExplanationVi: g.ExplanationVI, CommonMistakes: mistakes,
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
