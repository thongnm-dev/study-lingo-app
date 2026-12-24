package service

import (
	"context"
	"encoding/json"
	"errors"
	"fmt"
	"hash/fnv"
	"math/rand/v2"
	"slices"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgtype"

	"github.com/thongnm-dev/study-lingo-app/backend/internal/lessonfile"
	"github.com/thongnm-dev/study-lingo-app/backend/internal/modules/content/domain"
	"github.com/thongnm-dev/study-lingo-app/backend/internal/modules/content/repository"
)

// Writer ghi một tệp bài học. Mọi thay đổi nằm trong giao dịch của người gọi.
type Writer struct {
	q      *repository.Queries
	header lessonfile.Header
	level  uuid.UUID
	sounds map[string]sound
	items  map[string]uuid.UUID
}

type sound struct {
	id        pgtype.UUID
	key, text string
}

// NewWriter chuẩn bị ghi một tệp. files là các bản thu đã chép vào kho, theo mã âm thanh trong tệp.
func NewWriter(ctx context.Context, tx pgx.Tx, header lessonfile.Header, level uuid.UUID, files map[string]domain.Asset) (*Writer, error) {
	w := &Writer{q: repository.New(tx), header: header, level: level, sounds: map[string]sound{}, items: map[string]uuid.UUID{}}
	for _, a := range header.Audio {
		s := sound{text: a.Text}
		if f, ok := files[a.ID]; ok {
			id, err := w.q.SaveAsset(ctx, repository.SaveAssetParams{StorageKey: f.Key, MimeType: f.Mime, Checksum: f.Checksum, License: f.License})
			if err != nil {
				return nil, fmt.Errorf("save audio %s: %w", a.ID, err)
			}
			s.id, s.key = pgtype.UUID{Bytes: id, Valid: true}, f.Key
		}
		w.sounds[a.ID] = s
	}
	return w, nil
}

// Level trả cấp của tệp đang ghi.
func (w *Writer) Level() uuid.UUID { return w.level }

// Sound trả bản thu theo mã âm thanh trong tệp. Kết quả không hợp lệ nghĩa là chưa thu.
func (w *Writer) Sound(id string) pgtype.UUID { return w.sounds[id].id }

// SoundKey trả khóa lưu trữ của bản thu, hoặc chuỗi rỗng.
func (w *Writer) SoundKey(id string) string { return w.sounds[id].key }

// UnitInput là phần riêng của một nhóm, bài hoặc bước. Trạng thái và tác giả lấy từ đầu tệp.
type UnitInput struct {
	Kind, Slug, TitleVi, IntroVi string
	Minutes                      int
	PassRatio                    float64
}

// SaveUnit ghi một bài và gỡ mục học, câu hỏi cũ của nó để ghi lại.
func (w *Writer) SaveUnit(ctx context.Context, in UnitInput) (uuid.UUID, error) {
	id, err := w.q.SaveUnit(ctx, repository.SaveUnitParams{
		LanguageCode: w.header.Language, LevelID: w.level, Kind: in.Kind, Slug: in.Slug, TitleVi: in.TitleVi, IntroVi: in.IntroVi,
		EstMinutes: pgtype.Int2{Int16: int16(in.Minutes), Valid: in.Minutes > 0}, PassRatio: in.PassRatio, //nolint:gosec // số phút của bài luôn nhỏ
		Status: w.header.Status, AuthorName: w.header.Author, ReviewerName: optional(w.header.Reviewer),
	})
	if errors.Is(err, pgx.ErrNoRows) {
		return id, fmt.Errorf("%s: %w", in.Slug, domain.ErrPublished)
	}
	if err != nil {
		return id, fmt.Errorf("save unit %s: %w", in.Slug, err)
	}
	if err := w.q.ClearUnitItems(ctx, id); err != nil {
		return id, fmt.Errorf("clear items: %w", err)
	}
	if err := w.q.ClearUnitQuestions(ctx, id); err != nil {
		return id, fmt.Errorf("clear questions: %w", err)
	}
	return id, nil
}

// ExampleInput là một câu ví dụ. Audio là mã âm thanh trong tệp.
type ExampleInput struct{ Text, Pinyin, Vi, Audio string }

// SaveItem ghi một mục học vào cuối bài.
func (w *Writer) SaveItem(ctx context.Context, unit uuid.UUID, kind, slug, label string, examples []ExampleInput) (uuid.UUID, error) {
	id, err := w.q.SaveItem(ctx, repository.SaveItemParams{
		LanguageCode: w.header.Language, Kind: kind, LevelID: w.level, Slug: slug, Label: label, Status: w.header.Status,
	})
	if err != nil {
		return id, fmt.Errorf("save item %s: %w", slug, err)
	}
	if err := w.LinkItem(ctx, unit, id, slug); err != nil {
		return id, err
	}
	if err := w.q.ClearExamples(ctx, id); err != nil {
		return id, fmt.Errorf("clear examples: %w", err)
	}
	for i, e := range examples {
		var annotation []byte
		if e.Pinyin != "" {
			if annotation, err = json.Marshal(map[string]string{"pinyin": e.Pinyin}); err != nil {
				return id, fmt.Errorf("encode pinyin: %w", err)
			}
		}
		err := w.q.AddExample(ctx, repository.AddExampleParams{
			ItemID: id, Ordinal: int16(i), Text: e.Text, Annotation: annotation, TranslationVi: e.Vi, AudioAssetID: w.Sound(e.Audio), //nolint:gosec // một mục chỉ có vài ví dụ
		})
		if err != nil {
			return id, fmt.Errorf("add example of %s: %w", slug, err)
		}
	}
	return id, nil
}

// LinkItem đặt một mục học đã có vào cuối bài, theo slug mà câu hỏi trong tệp dùng để nhắc tới nó.
func (w *Writer) LinkItem(ctx context.Context, unit, id uuid.UUID, slug string) error {
	used, err := w.q.ItemUsedElsewhere(ctx, repository.ItemUsedElsewhereParams{ItemID: id, UnitID: unit})
	if err != nil {
		return fmt.Errorf("check item %s: %w", slug, err)
	}
	if used {
		return fmt.Errorf("%s: %w", slug, domain.ErrItemTaken)
	}
	err = w.q.AddUnitItem(ctx, repository.AddUnitItemParams{
		UnitID: unit, ItemID: id, LanguageCode: w.header.Language, Ordinal: int16(len(w.items)), //nolint:gosec // một bài chỉ có vài chục mục
	})
	if err != nil {
		return fmt.Errorf("add item %s: %w", slug, err)
	}
	w.items[slug] = id
	return nil
}

// Examples đổi câu ví dụ tiếng Anh hoặc tiếng Nhật sang dạng để ghi.
func Examples(list []lessonfile.Example) []ExampleInput {
	out := make([]ExampleInput, len(list))
	for i, e := range list {
		out[i] = ExampleInput{Text: e.Text, Vi: e.VI, Audio: e.Audio}
	}
	return out
}

// SaveQuestions ghi câu hỏi của một phần trong bài. Phải gọi sau khi ghi hết mục học của tệp.
func (w *Writer) SaveQuestions(ctx context.Context, unit uuid.UUID, stage string, questions []lessonfile.Question) error {
	for i, q := range questions {
		if err := w.saveQuestion(ctx, unit, stage, i, q); err != nil {
			return fmt.Errorf("question %s: %w", q.ID, err)
		}
	}
	return nil
}

func (w *Writer) saveQuestion(ctx context.Context, unit uuid.UUID, stage string, ordinal int, q lessonfile.Question) error {
	slug := w.header.Slug + "/" + q.ID
	id, err := w.q.SaveQuestion(ctx, repository.SaveQuestionParams{LanguageCode: w.header.Language, Slug: slug, Skill: q.Skill, Type: q.Type})
	if err != nil {
		return err
	}
	err = w.q.AddUnitQuestion(ctx, repository.AddUnitQuestionParams{
		UnitID: unit, QuestionID: id, Stage: stage, Ordinal: int16(ordinal), //nolint:gosec // một bài chỉ có vài chục câu
	})
	if err != nil {
		return err
	}
	if err := w.q.ClearQuestionItems(ctx, id); err != nil {
		return err
	}
	for _, item := range q.Items {
		if err := w.q.AddQuestionItem(ctx, repository.AddQuestionItemParams{ItemID: w.items[item], QuestionID: id}); err != nil {
			return err
		}
	}
	prompt, answer, err := w.encode(slug, q)
	if err != nil {
		return err
	}
	version := repository.KeepQuestionVersionParams{
		QuestionID: id, Prompt: prompt, AnswerKey: answer, ExplanationVi: optional(q.ExplainVI), Status: w.header.Status,
	}
	kept, err := w.q.KeepQuestionVersion(ctx, version)
	if err != nil || kept > 0 {
		return err
	}
	if err := w.q.RetireQuestionVersions(ctx, id); err != nil {
		return err
	}
	return w.q.AddQuestionVersion(ctx, repository.AddQuestionVersionParams{
		QuestionID: id, Prompt: prompt, AnswerKey: answer, ExplanationVi: version.ExplanationVi, Status: version.Status,
	})
}

// prompt là phần người học nhìn thấy của câu hỏi.
type prompt struct {
	PromptVi string       `json:"promptVi"`
	Text     string       `json:"text,omitempty"`
	Audio    *promptAudio `json:"audio,omitempty"`
	Options  []string     `json:"options,omitempty"`
	Left     []string     `json:"left,omitempty"`
	Right    []string     `json:"right,omitempty"`
	Tokens   []string     `json:"tokens,omitempty"`
	Hanzi    string       `json:"hanzi,omitempty"`
	CheckVi  []string     `json:"checkVi,omitempty"`
	HintVi   string       `json:"hintVi,omitempty"`
}

// promptAudio luôn kèm lời thu, để câu nghe vẫn làm được khi chưa có bản thu.
type promptAudio struct {
	Text string `json:"text"`
	Src  string `json:"src"`
}

func (w *Writer) encode(slug string, q lessonfile.Question) (promptJSON, answerJSON []byte, err error) {
	p := prompt{
		PromptVi: q.PromptVI, Text: q.Text, Options: q.Options, Tokens: q.Tokens, Hanzi: q.Hanzi, CheckVi: q.CheckVI, HintVi: q.HintVI,
	}
	if q.Audio != "" {
		s := w.sounds[q.Audio]
		p.Audio = &promptAudio{Text: s.text, Src: s.key}
	}
	answer := map[string]any{}
	switch q.Type {
	case "choice", "tone":
		answer["choice"] = q.Answer
	case "fill":
		answer["accept"] = q.Accept
	case "order":
		answer["order"] = q.Order
	case "match":
		pairs := map[string]string{}
		for _, pair := range q.Pairs {
			pairs[pair.Left] = pair.Right
			p.Left, p.Right = append(p.Left, pair.Left), append(p.Right, pair.Right)
		}
		answer["pairs"] = pairs
		shuffle(slug, p.Right)
	}
	if promptJSON, err = json.Marshal(p); err != nil {
		return nil, nil, fmt.Errorf("encode prompt: %w", err)
	}
	if answerJSON, err = json.Marshal(answer); err != nil {
		return nil, nil, fmt.Errorf("encode answer: %w", err)
	}
	return promptJSON, answerJSON, nil
}

// shuffle đảo cố định theo mã câu, để nhập lại không sinh bản câu hỏi mới. Kết quả luôn khác thứ tự đáp án.
func shuffle(seed string, list []string) {
	h := fnv.New64a()
	_, _ = h.Write([]byte(seed)) // fnv không bao giờ trả lỗi
	original := slices.Clone(list)
	r := rand.New(rand.NewPCG(h.Sum64(), 0)) //nolint:gosec // chỉ để xáo thẻ, không phải bí mật
	r.Shuffle(len(list), func(i, j int) { list[i], list[j] = list[j], list[i] })
	if slices.Equal(list, original) {
		copy(list, append(slices.Clone(original[1:]), original[0]))
	}
}

// Found là một bài đã có trong cơ sở dữ liệu.
type Found struct {
	ID           uuid.UUID
	Kind, Status string
}

// Find tìm bài theo slug. Trả nil nếu chưa có.
func (w *Writer) Find(ctx context.Context, slug string) (*Found, error) {
	row, err := w.q.FindUnit(ctx, repository.FindUnitParams{LanguageCode: w.header.Language, Slug: slug})
	if errors.Is(err, pgx.ErrNoRows) {
		return nil, nil
	}
	if err != nil {
		return nil, fmt.Errorf("find unit %s: %w", slug, err)
	}
	found := Found(row)
	return &found, nil
}

// Group tìm chương hoặc chặng chứa bài. Bài đã phát hành phải nằm trong nhóm đã phát hành.
func (w *Writer) Group(ctx context.Context, kind, slug string) (uuid.UUID, error) {
	group, err := w.Find(ctx, slug)
	if err != nil {
		return uuid.Nil, err
	}
	if group == nil || group.Kind != kind {
		return uuid.Nil, fmt.Errorf("%s: %w", slug, domain.ErrNoGroup)
	}
	if w.header.Status == domain.Published && group.Status != domain.Published {
		return uuid.Nil, fmt.Errorf("%s: %w", slug, domain.ErrGroupDraft)
	}
	return group.ID, nil
}

// SetRequires thay điều kiện học của một bài.
func (w *Writer) SetRequires(ctx context.Context, unit uuid.UUID, requires []uuid.UUID) error {
	if err := w.q.ClearPrerequisites(ctx, unit); err != nil {
		return fmt.Errorf("clear prerequisites: %w", err)
	}
	for _, r := range requires {
		if err := w.q.AddPrerequisite(ctx, repository.AddPrerequisiteParams{UnitID: unit, RequiresUnitID: r, LanguageCode: w.header.Language}); err != nil {
			return fmt.Errorf("add prerequisite: %w", err)
		}
	}
	cycle, err := w.q.HasPrerequisiteCycle(ctx, unit)
	if err != nil {
		return fmt.Errorf("check prerequisites: %w", err)
	}
	if cycle {
		return domain.ErrCycle
	}
	return nil
}

func optional(s string) pgtype.Text { return pgtype.Text{String: s, Valid: s != ""} }
