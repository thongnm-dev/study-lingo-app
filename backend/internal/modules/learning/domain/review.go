package domain

import (
	"errors"
	"fmt"
	"math"
	"strings"
	"time"
	"unicode/utf8"

	"github.com/google/uuid"
	"github.com/open-spaced-repetition/go-fsrs/v4"
)

// Các loại thẻ ôn. Từ và mẫu câu ôn chung một phiên. Chữ viết có phiên riêng, với thẻ đọc và thẻ viết.
const (
	VocabCard   = "vocab"
	GrammarCard = "grammar"
	ReadCard    = "read"
	WriteCard   = "write"
)

// RecallFacet là mặt nhớ nghĩa của từ và mẫu câu. Chữ viết dùng ReadCard và WriteCard làm mặt.
const RecallFacet = "recall"

// ErrBadReview là lỗi khi mức nhớ không nằm trong bốn mức.
var ErrBadReview = errors.New("review rating must be between 1 and 4")

// CardKind trả loại thẻ của một mục học, hoặc chuỗi rỗng nếu mục không ôn bằng thẻ.
func CardKind(itemKind string) string {
	switch {
	case strings.HasSuffix(itemKind, "_vocab"):
		return VocabCard
	case strings.HasSuffix(itemKind, "_grammar"):
		return GrammarCard
	}
	return ""
}

// Facets trả các mặt cần ôn của một mục học. Âm ghép như きゃ gồm hai chữ đã học viết riêng, nên chỉ ôn đọc.
func Facets(itemKind, label string) []string {
	switch {
	case CardKind(itemKind) != "":
		return []string{RecallFacet}
	case !strings.HasSuffix(itemKind, "_kana") && !strings.HasSuffix(itemKind, "_kanji"):
		return nil
	case utf8.RuneCountInString(label) > 1:
		return []string{ReadCard}
	}
	return []string{ReadCard, WriteCard}
}

// Card là thẻ ôn của một người cho một mặt của một mục học.
type Card struct {
	ID     uuid.UUID
	ItemID uuid.UUID
	Facet  string
	// Stability là số ngày để khả năng nhớ giảm còn 90%. Bằng 0 khi chưa ôn lần nào.
	Stability  float64
	Difficulty float64
	DueAt      time.Time
	ReviewedAt *time.Time
}

// Review là một lần người học tự đánh giá một thẻ.
type Review struct {
	ID         uuid.UUID
	CardID     uuid.UUID
	Rating     int16
	ReviewedAt time.Time
	UsedHint   bool
}

// hard là mức cao nhất khi đã mở gợi ý.
const hard = 2

// Capped trả mức được tính: đã mở gợi ý thì cao nhất là Khó.
func (r Review) Capped() int16 {
	if r.UsedHint {
		return min(r.Rating, hard)
	}
	return r.Rating
}

// schedulers giữ tham số lịch ôn riêng của từng ngôn ngữ. Cả ba dùng bộ mặc định tới khi có dữ liệu thật để chỉnh.
var schedulers = map[string]*fsrs.FSRS{"en": newScheduler(), "ja": newScheduler(), "zh": newScheduler()}

func newScheduler() *fsrs.FSRS {
	p := fsrs.DefaultParam()
	// Lịch tính theo ngày. Thẻ quên được thiết bị cho ôn lại ngay trong phiên, không cần bước tính bằng phút.
	p.EnableShortTerm = false
	return fsrs.NewFSRS(p)
}

func (c Card) memory() fsrs.Card {
	card := fsrs.NewCard(c.DueAt)
	if c.ReviewedAt != nil {
		card.State, card.Stability, card.Difficulty, card.LastReview = fsrs.Review, c.Stability, c.Difficulty, *c.ReviewedAt
	}
	return card
}

// After trả thẻ sau khi được đánh giá.
func (c Card) After(lang string, rating int16, at time.Time) (Card, error) {
	next, err := schedulers[lang].Next(c.memory(), at, fsrs.Rating(rating)) //nolint:gosec // mức chỉ từ 1 đến 4
	if err != nil {
		return c, fmt.Errorf("schedule card: %w", err)
	}
	c.Stability, c.Difficulty, c.DueAt, c.ReviewedAt = next.Card.Stability, next.Card.Difficulty, next.Card.Due, &at
	return c, nil
}

// Days cho biết mỗi mức Quên, Khó, Nhớ, Dễ sẽ hẹn ôn lại sau mấy ngày.
func (c Card) Days(lang string, at time.Time) ([4]int, error) {
	var days [4]int
	for i := range days {
		next, err := c.After(lang, int16(i+1), at) //nolint:gosec // i chỉ từ 0 đến 3
		if err != nil {
			return days, err
		}
		days[i] = int(math.Round(next.DueAt.Sub(at).Hours() / 24))
	}
	return days, nil
}

// Strength xếp mức nhớ từ 0 (chưa ôn) tới 4 (nhớ lâu trên hai tháng).
func (c Card) Strength() int {
	switch {
	case c.ReviewedAt == nil:
		return 0
	case c.Stability < 7:
		return 1
	case c.Stability < 21:
		return 2
	case c.Stability < 60:
		return 3
	}
	return 4
}

// DueCard là một thẻ tới hạn kèm loại và số ngày hẹn lại của bốn mức.
type DueCard struct {
	Card
	Kind string
	Days [4]int
}

// ReviewPlan là lịch ôn của một ngôn ngữ trong hôm nay.
type ReviewPlan struct {
	// Due là mọi thẻ tới hạn, thẻ quá hạn lâu nhất đứng trước.
	Due []DueCard
	// NextAt là lúc có thẻ kế tiếp sau hôm nay. nil nếu không có.
	NextAt *time.Time
}

// sessionSize giữ một phiên ôn ngắn, còn thẻ thì ôn tiếp phiên sau.
const sessionSize = 20

// Session trả các thẻ của phiên ôn kế tiếp.
func (p ReviewPlan) Session() []DueCard { return p.Due[:min(sessionSize, len(p.Due))] }

// Count đếm thẻ tới hạn của một loại.
func (p ReviewPlan) Count(kind string) (n int) {
	for _, c := range p.Due {
		if c.Kind == kind {
			n++
		}
	}
	return n
}

// ScriptCards là thẻ đọc và thẻ viết của một chữ. nil nghĩa là chưa vào lịch ôn.
type ScriptCards struct{ Read, Write *Card }

// ErrBadHandwriting là lỗi khi kết quả viết thiếu thông tin hoặc mục học không phải chữ viết tay được.
var ErrBadHandwriting = errors.New("malformed handwriting result")

// Handwriting là kết quả viết một chữ, do thiết bị chấm.
type Handwriting struct {
	ID       uuid.UUID
	ItemID   uuid.UUID
	Passed   bool
	UsedHint bool
	// Tries là số lần đã viết chữ này trong lượt.
	Tries             int16
	Issues            []string
	EvaluatorVersion  string
	StrokeDataVersion string
	WrittenAt         time.Time
}

// Waiver là kết quả kiểm tra để bỏ qua các bài đã biết.
type Waiver struct {
	Attempt        Attempt
	Correct, Total int
	Passed         bool
	Units          []uuid.UUID
	// Read là các chữ cần giữ trong lịch ôn đọc, theo thứ tự ôn.
	Read []uuid.UUID
}
