package domain

import (
	"encoding/json"
	"fmt"
	"maps"
	"slices"
	"strings"

	"golang.org/x/text/unicode/norm"
)

type answer struct {
	Choice string            `json:"choice"`
	Text   string            `json:"text"`
	Accept []string          `json:"accept"`
	Pairs  map[string]string `json:"pairs"`
	Order  []string          `json:"order"`
}

// SelfAssessed cho biết người học tự đánh giá câu này, nên nó không tính vào điểm.
func SelfAssessed(questionType string) bool {
	return questionType == "speak" || questionType == "write_hanzi"
}

// Grade chấm một câu trả lời. Kết quả nil nghĩa là câu tự đánh giá.
// Web và app chấm theo cùng luật để phản hồi ngay, xem testdata/grading_cases.json.
func Grade(questionType string, key, given json.RawMessage) (*bool, error) {
	if SelfAssessed(questionType) {
		return nil, nil
	}
	var want, got answer
	if err := json.Unmarshal(key, &want); err != nil {
		return nil, fmt.Errorf("decode answer key: %w", err)
	}
	if err := json.Unmarshal(given, &got); err != nil {
		return nil, ErrBadAnswer
	}
	correct := false
	switch questionType {
	case "choice", "tone":
		correct = got.Choice == want.Choice
	case "fill":
		text := normalize(got.Text)
		correct = text != "" && slices.ContainsFunc(want.Accept, func(s string) bool { return normalize(s) == text })
	case "match":
		correct = maps.Equal(got.Pairs, want.Pairs)
	case "order":
		correct = slices.Equal(got.Order, want.Order)
	default:
		return nil, fmt.Errorf("unknown question type %q", questionType)
	}
	return &correct, nil
}

// normalize bỏ qua khác biệt không liên quan tới kiến thức: chữ hoa, khoảng trắng, dấu câu cuối, kiểu dấu nháy.
func normalize(s string) string {
	s = norm.NFC.String(strings.ReplaceAll(s, "’", "'"))
	s = strings.Join(strings.Fields(strings.ToLower(s)), " ")
	return strings.TrimSpace(strings.TrimRight(s, ".!?。！？…"))
}
