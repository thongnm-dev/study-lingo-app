package service

import "testing"

func TestRomaji(t *testing.T) {
	t.Parallel()
	for kana, want := range map[string]string{
		"がくせい": "gakusei", "がっこう": "gakkou", "きゃく": "kyaku", "しゃしん": "shashin", "じゅう": "juu", "コーヒー": "kohi",
		"いっしょ": "issho", "ティー": "tei", "〜は〜です": "〜ha〜desu", "": "",
	} {
		if got := Romaji(kana); got != want {
			t.Errorf("Romaji(%s) = %s, want %s", kana, got, want)
		}
	}
}
