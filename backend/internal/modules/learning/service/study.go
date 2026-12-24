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
	"github.com/jackc/pgx/v5/pgtype"

	"github.com/thongnm-dev/study-lingo-app/backend/internal/modules/content"
	"github.com/thongnm-dev/study-lingo-app/backend/internal/modules/learning/domain"
	"github.com/thongnm-dev/study-lingo-app/backend/internal/modules/learning/repository"
)

// Path trả mọi bài ở cấp đang học kèm trạng thái.
func (s *Service) Path(ctx context.Context, userID uuid.UUID, lang string) (domain.Path, error) {
	level, units, err := s.units(ctx, userID, lang)
	if err != nil {
		return domain.Path{}, err
	}
	return path(ctx, s.q, userID, lang, level, units)
}

// units trả cấp đang học và mọi bài của cấp đó.
func (s *Service) units(ctx context.Context, userID uuid.UUID, lang string) (string, []content.Unit, error) {
	levelID, err := s.q.GetEnrollment(ctx, repository.GetEnrollmentParams{UserID: userID, LanguageCode: lang})
	if errors.Is(err, pgx.ErrNoRows) {
		return "", nil, domain.ErrNotEnrolled
	}
	if err != nil {
		return "", nil, fmt.Errorf("get enrollment: %w", err)
	}
	languages, err := s.catalog.Languages(ctx)
	if err != nil {
		return "", nil, err
	}
	code := ""
	for _, l := range languages {
		for _, level := range l.Levels {
			if level.ID == levelID {
				code = level.Code
			}
		}
	}
	units, err := s.catalog.Units(ctx, lang, levelID)
	return code, units, err
}

func path(ctx context.Context, q *repository.Queries, userID uuid.UUID, lang, level string, units []content.Unit) (domain.Path, error) {
	progress, err := q.ListProgress(ctx, repository.ListProgressParams{UserID: userID, LanguageCode: lang})
	if err != nil {
		return domain.Path{}, fmt.Errorf("list progress: %w", err)
	}
	p := domain.Path{Level: level, Units: make(map[uuid.UUID]domain.UnitState, len(units))}
	for _, u := range units {
		p.Units[u.ID] = domain.UnitState{Unit: u, State: domain.Open}
	}
	for _, row := range progress {
		if u, ok := p.Units[row.UnitID]; ok {
			u.State, u.StudiedAt = domain.State(row.Status), row.UpdatedAt
			p.Units[row.UnitID] = u
		}
	}
	for id, u := range p.Units {
		if u.State == domain.Completed {
			continue
		}
		for _, r := range u.Requires {
			// Bài yêu cầu đã bị thu hồi thì bỏ qua, để người học không bị kẹt.
			if required, ok := p.Units[r]; ok && required.State != domain.Completed {
				u.Missing = append(u.Missing, domain.Ref{ID: r, TitleVi: required.TitleVi})
			}
		}
		if len(u.Missing) > 0 {
			u.State = domain.Locked
			p.Units[id] = u
		}
	}
	return p, nil
}

// Lesson mở một bài để học. kind là loại bài mà module ngôn ngữ chờ đợi.
func (s *Service) Lesson(ctx context.Context, userID uuid.UUID, lang, kind string, unitID uuid.UUID) (domain.Lesson, error) {
	path, err := s.Path(ctx, userID, lang)
	if err != nil {
		return domain.Lesson{}, err
	}
	unit, err := openUnit(path, unitID)
	if err != nil {
		return domain.Lesson{}, err
	}
	if unit.Kind != kind {
		return domain.Lesson{}, domain.ErrNotFound
	}
	lesson := domain.Lesson{UnitState: unit}
	questions, err := s.catalog.Questions(ctx, unitID)
	if err != nil {
		return domain.Lesson{}, err
	}
	for _, q := range questions {
		if q.Current {
			lesson.Questions = append(lesson.Questions, q)
		}
	}
	progress, err := s.q.GetProgress(ctx, repository.GetProgressParams{UserID: userID, UnitID: unitID})
	if err != nil && !errors.Is(err, pgx.ErrNoRows) {
		return domain.Lesson{}, fmt.Errorf("get progress: %w", err)
	}
	lesson.Position, lesson.SavedAt, lesson.FinishedAt = progress.Position, progress.SavedAt, progress.FinishedAt
	return lesson, nil
}

func openUnit(path domain.Path, unitID uuid.UUID) (domain.UnitState, error) {
	unit, ok := path.Units[unitID]
	if !ok {
		return unit, domain.ErrNotFound
	}
	if unit.State == domain.Locked {
		return unit, &domain.LockedError{Missing: unit.Missing}
	}
	return unit, nil
}

// SavePosition lưu chỗ đang học dở. Vị trí cũ hơn cái đang có thì bị bỏ qua.
func (s *Service) SavePosition(ctx context.Context, userID uuid.UUID, lang string, unitID uuid.UUID, position json.RawMessage, savedAt time.Time) error {
	path, err := s.Path(ctx, userID, lang)
	if err != nil {
		return err
	}
	if _, err := openUnit(path, unitID); err != nil {
		return err
	}
	questions, err := s.catalog.Questions(ctx, unitID)
	if err != nil {
		return err
	}
	if len(questions) == 0 {
		return domain.ErrNotFound
	}
	err = s.q.SavePosition(ctx, repository.SavePositionParams{
		UserID: userID, UnitID: unitID, LanguageCode: lang, Position: position, SavedAt: &savedAt,
	})
	if err != nil {
		return fmt.Errorf("save position: %w", err)
	}
	return nil
}

// Submit chấm và ghi một lượt học. Gửi lại cùng một lượt thì trả kết quả cũ.
func (s *Service) Submit(ctx context.Context, userID uuid.UUID, zone *time.Location, lang string, attempt domain.Attempt) (domain.Result, error) {
	payload, err := json.Marshal(attempt)
	if err != nil {
		return domain.Result{}, fmt.Errorf("encode attempt: %w", err)
	}
	hash := sha256.Sum256(payload)
	// Đồng hồ của thiết bị có thể chạy nhanh.
	if now := time.Now(); attempt.CompletedAt.After(now) {
		attempt.CompletedAt = now
	}
	if attempt.StartedAt.After(attempt.CompletedAt) {
		attempt.StartedAt = attempt.CompletedAt
	}
	// Đọc nội dung trước giao dịch, để một yêu cầu không giữ hai kết nối cùng lúc.
	level, units, err := s.units(ctx, userID, lang)
	if err != nil {
		return domain.Result{}, err
	}
	questions, err := s.catalog.Questions(ctx, attempt.UnitID)
	if err != nil {
		return domain.Result{}, err
	}
	items, err := s.catalog.Items(ctx, attempt.UnitID)
	if err != nil {
		return domain.Result{}, err
	}
	var cards []uuid.UUID
	for _, item := range items {
		if domain.CardKind(item.Kind) != "" {
			cards = append(cards, item.ID)
		}
	}
	var result domain.Result
	err = pgx.BeginFunc(ctx, s.pool, func(tx pgx.Tx) error {
		q := s.q.WithTx(tx)
		if _, err := q.LockEnrollment(ctx, repository.LockEnrollmentParams{UserID: userID, LanguageCode: lang}); errors.Is(err, pgx.ErrNoRows) {
			return domain.ErrNotEnrolled
		} else if err != nil {
			return fmt.Errorf("lock enrollment: %w", err)
		}
		before, err := path(ctx, q, userID, lang, level, units)
		if err != nil {
			return err
		}
		if result, err = submit(ctx, q, userID, zone, before, questions, attempt, hash[:]); err != nil || !result.Passed {
			return err
		}
		// Học xong bài thì từ và mẫu câu của bài vào lịch ôn, bắt đầu từ hôm sau.
		if err := addCards(ctx, q, userID, lang, cards, midnight(attempt.CompletedAt, zone, 1)); err != nil {
			return err
		}
		after, err := path(ctx, q, userID, lang, level, units)
		if err != nil {
			return err
		}
		// Các bài cần bài này và nay đã mở.
		for id, u := range after.Units {
			if u.State == domain.Open && slices.Contains(u.Requires, attempt.UnitID) {
				result.Unlocked = append(result.Unlocked, id)
			}
		}
		return nil
	})
	return result, err
}

func submit(ctx context.Context, q *repository.Queries, userID uuid.UUID, zone *time.Location, path domain.Path, questions []content.Question, attempt domain.Attempt, hash []byte) (domain.Result, error) {
	previous, err := q.GetAttempt(ctx, attempt.ID)
	if err == nil {
		if previous.UserID != userID || !bytes.Equal(previous.PayloadHash, hash) {
			return domain.Result{}, domain.ErrAttemptConflict
		}
		return domain.Result{Passed: previous.Passed, Correct: int(previous.CorrectCount), Total: int(previous.TotalCount)}, nil
	}
	if !errors.Is(err, pgx.ErrNoRows) {
		return domain.Result{}, fmt.Errorf("get attempt: %w", err)
	}
	unit, err := openUnit(path, attempt.UnitID)
	if err != nil {
		return domain.Result{}, err
	}
	if len(questions) == 0 {
		return domain.Result{}, domain.ErrNotFound
	}
	result, marks, err := grade(questions, attempt.Answers, unit.PassRatio)
	if err != nil {
		return domain.Result{}, err
	}
	if err := save(ctx, q, userID, unit.Lang, attempt, hash, result, marks); err != nil {
		return domain.Result{}, err
	}
	if result.Passed {
		if err := addEvent(ctx, q, userID, zone, unit.Lang, attempt, result); err != nil {
			return domain.Result{}, err
		}
	}
	return result, nil
}

// mark là một câu trả lời đã chấm. correct nil là câu tự đánh giá.
type mark struct {
	domain.Answer
	correct *bool
}

// grade chấm một lượt. Nếu bài có phần kiểm tra thì chỉ phần đó tính điểm, vì phần luyện có gợi ý.
// Câu trả lời cho bản câu hỏi cũ vẫn được chấm theo bản đó.
func grade(questions []content.Question, answers []domain.Answer, passRatio float64) (domain.Result, []mark, error) {
	hasQuiz := slices.ContainsFunc(questions, func(q content.Question) bool { return q.Current && q.Stage != "practice" })
	versions, counted := map[uuid.UUID]content.Question{}, map[uuid.UUID]bool{}
	for _, q := range questions {
		versions[q.ID] = q
		if q.Current && !domain.SelfAssessed(q.Type) && (!hasQuiz || q.Stage != "practice") {
			counted[q.QuestionID] = false
		}
	}
	var marks []mark
	answered := map[uuid.UUID]bool{}
	for _, a := range answers {
		q, known := versions[a.VersionID]
		if !known || answered[q.QuestionID] {
			continue
		}
		correct, err := domain.Grade(q.Type, q.Answer, a.Answer)
		if err != nil {
			return domain.Result{}, nil, err
		}
		answered[q.QuestionID] = true
		marks = append(marks, mark{Answer: a, correct: correct})
		if _, ok := counted[q.QuestionID]; ok && correct != nil {
			counted[q.QuestionID] = *correct
		}
	}
	result := domain.Result{Total: len(counted), Passed: true}
	for id, correct := range counted {
		if correct {
			result.Correct++
		}
		result.Passed = result.Passed && answered[id]
	}
	result.Passed = result.Passed && result.Ratio() >= passRatio
	return result, marks, nil
}

func save(ctx context.Context, q *repository.Queries, userID uuid.UUID, lang string, attempt domain.Attempt, hash []byte, result domain.Result, marks []mark) error {
	err := q.AddAttempt(ctx, repository.AddAttemptParams{
		ID: attempt.ID, UserID: userID, LanguageCode: lang, UnitID: pgtype.UUID{Bytes: attempt.UnitID, Valid: true},
		StartedAt: attempt.StartedAt, CompletedAt: attempt.CompletedAt, ActiveSeconds: attempt.ActiveSeconds,
		CorrectCount: int16(result.Correct), TotalCount: int16(result.Total), Passed: result.Passed, PayloadHash: hash, //nolint:gosec // một bài chỉ có vài chục câu
	})
	if err != nil {
		return fmt.Errorf("add attempt: %w", err)
	}
	for _, m := range marks {
		params := repository.AddAnswerParams{AttemptID: attempt.ID, QuestionVersionID: m.VersionID, Answer: m.Answer.Answer, AnsweredAt: m.AnsweredAt}
		if m.correct != nil {
			params.IsCorrect = pgtype.Bool{Bool: *m.correct, Valid: true}
		}
		if err := q.AddAnswer(ctx, params); err != nil {
			return fmt.Errorf("add answer: %w", err)
		}
	}
	err = q.FinishUnit(ctx, repository.FinishUnitParams{
		UserID: userID, UnitID: attempt.UnitID, LanguageCode: lang, Passed: result.Passed, Ratio: result.Ratio(), FinishedAt: attempt.CompletedAt,
	})
	if err != nil {
		return fmt.Errorf("finish unit: %w", err)
	}
	return nil
}

// addEvent báo cho phần thưởng và thông báo. Mã sự kiện là mã lượt học nên mỗi lượt chỉ có một.
func addEvent(ctx context.Context, q *repository.Queries, userID uuid.UUID, zone *time.Location, lang string, attempt domain.Attempt, result domain.Result) error {
	payload, err := json.Marshal(map[string]any{
		"unitId": attempt.UnitID, "correct": result.Correct, "total": result.Total, "activeSeconds": attempt.ActiveSeconds,
	})
	if err != nil {
		return fmt.Errorf("encode event: %w", err)
	}
	return saveEvent(ctx, q, userID, zone, lang, "unit.completed", attempt.ID, attempt.CompletedAt, payload)
}

func saveEvent(ctx context.Context, q *repository.Queries, userID uuid.UUID, zone *time.Location, lang, kind string, id uuid.UUID, at time.Time, payload json.RawMessage) error {
	y, m, d := at.In(zone).Date()
	err := q.AddEvent(ctx, repository.AddEventParams{
		ID: id, UserID: userID, LanguageCode: lang, Type: kind, OccurredAt: at,
		LocalDate: pgtype.Date{Time: time.Date(y, m, d, 0, 0, 0, 0, time.UTC), Valid: true}, Payload: payload,
	})
	if err != nil {
		return fmt.Errorf("add event: %w", err)
	}
	return nil
}
