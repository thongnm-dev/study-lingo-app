package domain

import (
	"encoding/json"
	"os"
	"testing"
)

func TestGrade_SharedCases(t *testing.T) {
	data, err := os.ReadFile("testdata/grading_cases.json")
	if err != nil {
		t.Fatal(err)
	}
	var cases []struct {
		Name, Type  string
		Key, Answer json.RawMessage
		Correct     *bool
	}
	if err := json.Unmarshal(data, &cases); err != nil {
		t.Fatal(err)
	}
	for _, c := range cases {
		t.Run(c.Name, func(t *testing.T) {
			got, err := Grade(c.Type, c.Key, c.Answer)
			if err != nil {
				t.Fatal(err)
			}
			if (got == nil) != (c.Correct == nil) || (got != nil && *got != *c.Correct) {
				t.Errorf("got %v, want %v", got, c.Correct)
			}
		})
	}
}
