package service

import (
	"context"
	"encoding/json"
	"errors"
	"fmt"
	"time"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgtype"

	"github.com/thongnm-dev/study-lingo-app/backend/internal/modules/learning/domain"
	"github.com/thongnm-dev/study-lingo-app/backend/internal/modules/learning/repository"
)

func (s *Service) enrolled(ctx context.Context, userID uuid.UUID, lang string) error {
	_, err := s.q.GetEnrollment(ctx, repository.GetEnrollmentParams{UserID: userID, LanguageCode: lang})
	if errors.Is(err, pgx.ErrNoRows) {
		return domain.ErrNotEnrolled
	}
	if err != nil {
		return fmt.Errorf("get enrollment: %w", err)
	}
	return nil
}

func toCard(r repository.GetCardRow) domain.Card {
	return domain.Card{ID: r.ID, ItemID: r.ItemID, Facet: r.Facet, Stability: r.Stability.Float64, Difficulty: r.Difficulty.Float64, DueAt: r.DueAt, ReviewedAt: r.LastReviewedAt}
}

var (
	recall = []string{domain.RecallFacet}
	script = []string{domain.ReadCard, domain.WriteCard}
)

// Cards trả thẻ ôn của các mục học, theo mã mục. Mục chưa vào lịch ôn thì không có.
func (s *Service) Cards(ctx context.Context, userID uuid.UUID, lang string, items []uuid.UUID) (map[uuid.UUID]domain.Card, error) {
	rows, err := s.q.ListCards(ctx, repository.ListCardsParams{UserID: userID, LanguageCode: lang, ItemIds: items, Facets: recall})
	if err != nil {
		return nil, fmt.Errorf("list cards: %w", err)
	}
	cards := make(map[uuid.UUID]domain.Card, len(rows))
	for _, r := range rows {
		cards[r.ItemID] = toCard(repository.GetCardRow(r))
	}
	return cards, nil
}

// ScriptCards trả thẻ đọc và thẻ viết của các chữ, theo mã mục.
func (s *Service) ScriptCards(ctx context.Context, userID uuid.UUID, lang string, items []uuid.UUID) (map[uuid.UUID]domain.ScriptCards, error) {
	rows, err := s.q.ListCards(ctx, repository.ListCardsParams{UserID: userID, LanguageCode: lang, ItemIds: items, Facets: script})
	if err != nil {
		return nil, fmt.Errorf("list script cards: %w", err)
	}
	cards := map[uuid.UUID]domain.ScriptCards{}
	for _, r := range rows {
		card, both := toCard(repository.GetCardRow(r)), cards[r.ItemID]
		if card.Facet == domain.ReadCard {
			both.Read = &card
		} else {
			both.Write = &card
		}
		cards[r.ItemID] = both
	}
	return cards, nil
}

// Reviews trả các từ và mẫu câu cần ôn trong hôm nay theo ngày của người học.
func (s *Service) Reviews(ctx context.Context, userID uuid.UUID, zone *time.Location, lang string) (domain.ReviewPlan, error) {
	return s.plan(ctx, userID, zone, lang, recall)
}

// ScriptReviews trả các thẻ đọc và viết chữ cần ôn trong hôm nay.
func (s *Service) ScriptReviews(ctx context.Context, userID uuid.UUID, zone *time.Location, lang string) (domain.ReviewPlan, error) {
	return s.plan(ctx, userID, zone, lang, script)
}

func (s *Service) plan(ctx context.Context, userID uuid.UUID, zone *time.Location, lang string, facets []string) (domain.ReviewPlan, error) {
	var plan domain.ReviewPlan
	if err := s.enrolled(ctx, userID, lang); err != nil {
		return plan, err
	}
	now := time.Now()
	tomorrow := midnight(now, zone, 1)
	rows, err := s.q.ListDueCards(ctx, repository.ListDueCardsParams{UserID: userID, LanguageCode: lang, Facets: facets, Before: tomorrow})
	if err != nil {
		return plan, fmt.Errorf("list due cards: %w", err)
	}
	ids := make([]uuid.UUID, len(rows))
	for i, r := range rows {
		ids[i] = r.ItemID
	}
	kinds, err := s.catalog.ItemKinds(ctx, lang, ids)
	if err != nil {
		return plan, err
	}
	for _, r := range rows {
		itemKind, visible := kinds[r.ItemID]
		if !visible {
			continue
		}
		kind := r.Facet
		if kind == domain.RecallFacet {
			kind = domain.CardKind(itemKind)
		}
		card := toCard(repository.GetCardRow(r))
		days, err := card.Days(lang, now)
		if err != nil {
			return plan, err
		}
		plan.Due = append(plan.Due, domain.DueCard{Card: card, Kind: kind, Days: days})
	}
	next, err := s.q.NextDue(ctx, repository.NextDueParams{UserID: userID, LanguageCode: lang, Facets: facets, After: tomorrow})
	if err != nil && !errors.Is(err, pgx.ErrNoRows) {
		return plan, fmt.Errorf("next due card: %w", err)
	}
	if err == nil {
		plan.NextAt = &next
	}
	return plan, nil
}

// midnight trả đầu ngày cách at một số ngày, theo múi giờ của người học.
func midnight(at time.Time, zone *time.Location, days int) time.Time {
	y, m, d := at.In(zone).Date()
	return time.Date(y, m, d+days, 0, 0, 0, 0, zone)
}

// SaveItem đưa một từ hoặc mẫu câu vào lịch ôn, tới hạn ngay. Đã có trong lịch thì giữ nguyên.
func (s *Service) SaveItem(ctx context.Context, userID uuid.UUID, lang string, item uuid.UUID) error {
	if err := s.enrolled(ctx, userID, lang); err != nil {
		return err
	}
	kinds, err := s.catalog.ItemKinds(ctx, lang, []uuid.UUID{item})
	if err != nil {
		return err
	}
	if domain.CardKind(kinds[item]) == "" {
		return domain.ErrNotFound
	}
	return addCards(ctx, s.q, userID, lang, domain.RecallFacet, []uuid.UUID{item}, time.Now())
}

func addCards(ctx context.Context, q *repository.Queries, userID uuid.UUID, lang, facet string, items []uuid.UUID, dueAt time.Time) error {
	if err := q.AddCards(ctx, repository.AddCardsParams{UserID: userID, LanguageCode: lang, Facet: facet, ItemIds: items, DueAt: dueAt}); err != nil {
		return fmt.Errorf("add cards: %w", err)
	}
	return nil
}

// Review ghi một lô kết quả ôn theo thứ tự và xếp lại lịch. Kết quả gửi lại hoặc thẻ không còn thì bị bỏ qua.
func (s *Service) Review(ctx context.Context, userID uuid.UUID, zone *time.Location, lang string, reviews []domain.Review) error {
	for _, r := range reviews {
		if r.Rating < 1 || r.Rating > 4 {
			return domain.ErrBadReview
		}
	}
	return pgx.BeginFunc(ctx, s.pool, func(tx pgx.Tx) error {
		q := s.q.WithTx(tx)
		if err := lock(ctx, q, userID, lang); err != nil {
			return err
		}
		recorded := 0
		for _, r := range reviews {
			added, err := review(ctx, q, userID, lang, r)
			if err != nil {
				return err
			}
			if added {
				recorded++
			}
		}
		if recorded == 0 {
			return nil
		}
		return addCountEvent(ctx, q, userID, zone, lang, "review.batch_recorded", recorded)
	})
}

// review ghi một kết quả. Trả false nếu bỏ qua.
func review(ctx context.Context, q *repository.Queries, userID uuid.UUID, lang string, r domain.Review) (bool, error) {
	row, err := q.GetCard(ctx, repository.GetCardParams{ID: r.CardID, UserID: userID, LanguageCode: lang})
	if errors.Is(err, pgx.ErrNoRows) {
		return false, nil
	}
	if err != nil {
		return false, fmt.Errorf("get card: %w", err)
	}
	// Đồng hồ của thiết bị có thể chạy nhanh.
	if now := time.Now(); r.ReviewedAt.After(now) {
		r.ReviewedAt = now
	}
	n, err := q.AddReviewLog(ctx, repository.AddReviewLogParams{
		ID: r.ID, CardID: r.CardID, Rating: r.Capped(), ReviewedAt: r.ReviewedAt, UsedHint: r.UsedHint,
	})
	if err != nil {
		return false, fmt.Errorf("add review log: %w", err)
	}
	if n == 0 {
		return false, nil
	}
	card := toCard(row)
	if card.ReviewedAt != nil && !r.ReviewedAt.After(*card.ReviewedAt) {
		// Kết quả tới muộn từ một thiết bị khác: giữ trong nhật ký, không kéo lùi lịch mới hơn.
		return true, nil
	}
	card, err = card.After(lang, r.Capped(), r.ReviewedAt)
	if err != nil {
		return false, err
	}
	err = q.ScheduleCard(ctx, repository.ScheduleCardParams{
		ID: card.ID, Stability: pgtype.Float8{Float64: card.Stability, Valid: true}, Difficulty: pgtype.Float8{Float64: card.Difficulty, Valid: true},
		DueAt: card.DueAt, LastReviewedAt: card.ReviewedAt,
	})
	if err != nil {
		return false, fmt.Errorf("schedule card: %w", err)
	}
	return true, nil
}

func addCountEvent(ctx context.Context, q *repository.Queries, userID uuid.UUID, zone *time.Location, lang, kind string, count int) error {
	payload, err := json.Marshal(map[string]any{"count": count})
	if err != nil {
		return fmt.Errorf("encode event: %w", err)
	}
	id, err := uuid.NewV7()
	if err != nil {
		return fmt.Errorf("create event id: %w", err)
	}
	return saveEvent(ctx, q, userID, zone, lang, kind, id, time.Now(), payload)
}
