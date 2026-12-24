package domain_test

import (
	"testing"
	"time"

	"github.com/thongnm-dev/study-lingo-app/backend/internal/modules/learning/domain"
)

func TestCard_RememberingSpacesReviewsOut(t *testing.T) {
	t.Parallel()
	now := time.Date(2026, 12, 24, 5, 0, 0, 0, time.UTC)
	card := domain.Card{DueAt: now}
	if card.Strength() != 0 {
		t.Errorf("new card strength = %d", card.Strength())
	}
	last := 0
	for range 5 {
		days, err := card.Days("ja", now)
		if err != nil {
			t.Fatal(err)
		}
		if days[0] < 1 || days[0] >= days[1] || days[1] >= days[2] || days[2] >= days[3] || days[2] <= last {
			t.Fatalf("days = %v after %d", days, last)
		}
		last = days[2]
		if card, err = card.After("ja", 3, now); err != nil {
			t.Fatal(err)
		}
		if !card.DueAt.Equal(now.AddDate(0, 0, last)) {
			t.Errorf("due %s, want after %d days", card.DueAt, last)
		}
		now = card.DueAt
	}
	if card.Strength() != 4 {
		t.Errorf("strength = %d with stability %f", card.Strength(), card.Stability)
	}
	forgotten, err := card.After("ja", 1, now)
	if err != nil || forgotten.Stability >= card.Stability || forgotten.DueAt.Sub(now) > 21*24*time.Hour {
		t.Errorf("forgotten = %+v, %v", forgotten, err)
	}
}

func TestReview_HintLimitsTheRating(t *testing.T) {
	t.Parallel()
	for rating, want := range map[int16]int16{1: 1, 2: 2, 3: 2, 4: 2} {
		if got := (domain.Review{Rating: rating, UsedHint: true}).Capped(); got != want {
			t.Errorf("%d with a hint = %d, want %d", rating, got, want)
		}
	}
	if got := (domain.Review{Rating: 4}).Capped(); got != 4 {
		t.Errorf("no hint = %d", got)
	}
}

func TestSearchKey_IgnoresCaseAndMarks(t *testing.T) {
	t.Parallel()
	if got := domain.SearchKey("Đại Học", "", "xué"); got != "dai hoc | xue" {
		t.Errorf("key = %q", got)
	}
}
