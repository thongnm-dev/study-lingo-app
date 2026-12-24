package service

import (
	"bytes"
	"context"
	"crypto/sha256"
	"encoding/json"
	"errors"
	"fmt"
	"slices"
	"time"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5"

	"github.com/thongnm-dev/study-lingo-app/backend/internal/modules/learning/domain"
	"github.com/thongnm-dev/study-lingo-app/backend/internal/modules/learning/repository"
)

// maxTries và maxIssues chặn số liệu vô lý từ thiết bị.
const maxTries, maxIssues = 100, 20

// waiverDays là số ngày để rải các chữ đã biết vào lịch ôn.
const waiverDays = 28

// SaveHandwriting ghi kết quả viết một chữ. Viết đạt thì chữ vào lịch ôn đọc và viết từ hôm sau.
func (s *Service) SaveHandwriting(ctx context.Context, userID uuid.UUID, zone *time.Location, lang string, h domain.Handwriting) error {
	if h.Tries < 1 || h.Tries > maxTries || len(h.Issues) > maxIssues || h.EvaluatorVersion == "" || h.StrokeDataVersion == "" {
		return domain.ErrBadHandwriting
	}
	items, err := s.catalog.ItemsByID(ctx, lang, []uuid.UUID{h.ItemID})
	if err != nil {
		return err
	}
	if len(items) == 0 {
		return domain.ErrNotFound
	}
	facets := domain.Facets(items[0].Kind, items[0].Label)
	if !slices.Contains(facets, domain.WriteCard) {
		return domain.ErrBadHandwriting
	}
	if now := time.Now(); h.WrittenAt.After(now) {
		h.WrittenAt = now
	}
	return pgx.BeginFunc(ctx, s.pool, func(tx pgx.Tx) error {
		q := s.q.WithTx(tx)
		if err := lock(ctx, q, userID, lang); err != nil {
			return err
		}
		n, err := q.AddHandwriting(ctx, repository.AddHandwritingParams{
			ID: h.ID, UserID: userID, ItemID: h.ItemID, LanguageCode: lang, Passed: h.Passed, UsedHint: h.UsedHint, Tries: h.Tries,
			Issues: append([]string{}, h.Issues...), EvaluatorVersion: h.EvaluatorVersion, StrokeDataVersion: h.StrokeDataVersion, WrittenAt: h.WrittenAt,
		})
		if err != nil {
			return fmt.Errorf("add handwriting: %w", err)
		}
		if n == 0 {
			return nil
		}
		if h.Passed {
			for _, facet := range facets {
				if err := addCards(ctx, q, userID, lang, facet, []uuid.UUID{h.ItemID}, midnight(h.WrittenAt, zone, 1)); err != nil {
					return err
				}
			}
		}
		return addCountEvent(ctx, q, userID, zone, lang, "handwriting.recorded", 1)
	})
}

// Waive ghi một lượt kiểm tra đầu vào. Đạt thì các bài được tính là đã xong. Gửi lại cùng một lượt không ghi thêm.
func (s *Service) Waive(ctx context.Context, userID uuid.UUID, zone *time.Location, lang string, w domain.Waiver) error {
	payload, err := json.Marshal(w.Attempt)
	if err != nil {
		return fmt.Errorf("encode attempt: %w", err)
	}
	hash := sha256.Sum256(payload)
	now := time.Now()
	return pgx.BeginFunc(ctx, s.pool, func(tx pgx.Tx) error {
		q := s.q.WithTx(tx)
		if err := lock(ctx, q, userID, lang); err != nil {
			return err
		}
		previous, err := q.GetAttempt(ctx, w.Attempt.ID)
		if err == nil {
			if previous.UserID != userID || !bytes.Equal(previous.PayloadHash, hash[:]) {
				return domain.ErrAttemptConflict
			}
			return nil
		}
		if !errors.Is(err, pgx.ErrNoRows) {
			return fmt.Errorf("get attempt: %w", err)
		}
		err = q.AddAttempt(ctx, repository.AddAttemptParams{
			ID: w.Attempt.ID, UserID: userID, LanguageCode: lang, Kind: "placement", StartedAt: now, CompletedAt: now,
			CorrectCount: int16(w.Correct), TotalCount: int16(w.Total), Passed: w.Passed, PayloadHash: hash[:], //nolint:gosec // bài kiểm tra chỉ có vài chục câu
		})
		if err != nil {
			return fmt.Errorf("add attempt: %w", err)
		}
		if !w.Passed {
			return nil
		}
		if err := q.WaiveUnits(ctx, repository.WaiveUnitsParams{UserID: userID, LanguageCode: lang, UnitIds: w.Units, CompletedAt: now}); err != nil {
			return fmt.Errorf("waive units: %w", err)
		}
		if err := q.SetKnowsKana(ctx, repository.SetKnowsKanaParams{UserID: userID, LanguageCode: lang}); err != nil {
			return fmt.Errorf("set knows kana: %w", err)
		}
		// Rải đều ra nhiều ngày, để người mới bỏ qua chặng Kana không bị dồn thẻ.
		dueAts := make([]time.Time, len(w.Read))
		for i := range dueAts {
			dueAts[i] = midnight(now, zone, 1+i*waiverDays/len(w.Read))
		}
		err = q.AddReadCards(ctx, repository.AddReadCardsParams{UserID: userID, LanguageCode: lang, ItemIds: w.Read, DueAts: dueAts})
		if err != nil {
			return fmt.Errorf("add read cards: %w", err)
		}
		return nil
	})
}

// lock bắt các lần ghi cùng lúc của một người trong một ngôn ngữ chờ nhau.
func lock(ctx context.Context, q *repository.Queries, userID uuid.UUID, lang string) error {
	_, err := q.LockEnrollment(ctx, repository.LockEnrollmentParams{UserID: userID, LanguageCode: lang})
	if errors.Is(err, pgx.ErrNoRows) {
		return domain.ErrNotEnrolled
	}
	if err != nil {
		return fmt.Errorf("lock enrollment: %w", err)
	}
	return nil
}
