package lessonfile

import (
	"fmt"
	"regexp"
	"strings"
	"unicode"
	"unicode/utf8"
)

// Furigana viết ngay trong câu: {学生|がくせい}.
var furigana = regexp.MustCompile(`\{([^{}|]+)\|([^{}|]+)\}`)

func plainJapanese(s string) string { return furigana.ReplaceAllString(s, "$1") }

func hasHan(s string) bool {
	return strings.ContainsFunc(s, func(r rune) bool { return unicode.Is(unicode.Han, r) })
}

func isKana(s string) bool {
	return s != "" && !strings.ContainsFunc(s, func(r rune) bool {
		return r != 'ー' && !unicode.Is(unicode.Hiragana, r) && !unicode.Is(unicode.Katakana, r)
	})
}

// ruby báo lỗi khi Kanji không có furigana, hoặc cách đọc không phải Kana.
func (c *checker) ruby(s string, path ...any) {
	for _, m := range furigana.FindAllStringSubmatch(s, -1) {
		if !isKana(m[2]) {
			c.add(fmt.Sprintf("furigana %q của %q phải là Kana", m[2], m[1]), path...)
		}
	}
	rest := furigana.ReplaceAllString(s, "")
	if hasHan(rest) {
		c.add(fmt.Sprintf("Kanji trong %q thiếu furigana, viết theo dạng {学生|がくせい}", s), path...)
	}
	if strings.ContainsAny(rest, "{}|") {
		c.add(fmt.Sprintf("furigana trong %q viết sai dạng", s), path...)
	}
}

func (c *checker) japanese(l JapaneseLesson) {
	c.require(l.Stage, "stage")
	if l.Ordinal <= 0 {
		c.add("ordinal phải lớn hơn 0", "ordinal")
	}
	c.oneOf(l.Track, "track", []string{"script", "vocabulary", "grammar", "skill", "level_test"})
	if l.Track == "script" && len(l.Kana)+len(l.Kanji) == 0 {
		c.add("bài chữ viết cần phần kana hoặc kanji", "track")
	}
	if l.Track == "vocabulary" && len(l.Vocab) == 0 {
		c.add("bài từ vựng cần phần vocab", "vocab")
	}
	if l.Track == "grammar" && len(l.Grammar) == 0 {
		c.add("bài ngữ pháp cần phần grammar", "grammar")
	}
	examples := func(list []Example, path ...any) {
		if len(list) == 0 {
			c.add("cần ít nhất một ví dụ", at(path, "examples")...)
		}
		for i, e := range list {
			p := at(path, "examples", i)
			c.require(e.Text, "text", p...)
			c.require(e.VI, "vi", p...)
			c.ruby(e.Text, at(p, "text")...)
			c.sound(e.Audio, plainJapanese(e.Text), p...)
		}
	}
	for i, k := range l.Kana {
		p := []any{"kana", i}
		c.item(k.Slug, p...)
		c.oneOf(k.Script, "script", []string{"hiragana", "katakana"}, p...)
		if !isKana(k.Symbol) {
			c.add("symbol phải là Kana", at(p, "symbol")...)
		}
		c.require(k.Romaji, "romaji", p...)
		c.sound(k.Audio, k.Symbol, p...)
	}
	for i, k := range l.Kanji {
		p := []any{"kanji", i}
		c.item(k.Slug, p...)
		if utf8.RuneCountInString(k.Symbol) != 1 || !hasHan(k.Symbol) {
			c.add("symbol phải là một chữ Kanji", at(p, "symbol")...)
		}
		c.require(k.VI, "vi", p...)
		c.require(k.HanViet, "han_viet", p...)
		c.require(k.Radical, "radical", p...)
		if k.StrokeCount <= 0 {
			c.add("stroke_count phải lớn hơn 0", at(p, "stroke_count")...)
		}
		if len(k.On)+len(k.Kun) == 0 {
			c.add("cần ít nhất một âm on hoặc kun", p...)
		}
	}
	for i, v := range l.Vocab {
		p := []any{"vocab", i}
		c.item(v.Slug, p...)
		c.require(v.Written, "written", p...)
		c.require(v.POS, "pos", p...)
		c.require(v.VI, "vi", p...)
		if !isKana(v.Kana) {
			c.add("kana chỉ được chứa Hiragana hoặc Katakana", at(p, "kana")...)
		}
		if hasHan(v.Written) {
			c.require(v.HanViet, "han_viet", p...)
		}
		c.sound(v.Audio, v.Written, p...)
		// Trong bài chữ viết, từ chỉ để thấy chữ được dùng ở đâu. Người học chưa đọc được cả câu.
		if l.Track != "script" || len(v.Examples) > 0 {
			examples(v.Examples, p...)
		}
	}
	for i, g := range l.Grammar {
		p := []any{"grammar", i}
		c.item(g.Slug, p...)
		c.require(g.Pattern, "pattern", p...)
		c.require(g.VI, "vi", p...)
		c.require(g.ExplanationVI, "explanation_vi", p...)
		c.ruby(g.ExplanationVI, at(p, "explanation_vi")...)
		c.oneOf(g.Politeness, "politeness", []string{"plain", "polite", "honorific", "humble"}, p...)
		if len(g.Connection) == 0 {
			c.add("thiếu connection", at(p, "connection")...)
		}
		examples(g.Examples, p...)
		c.mistakes(g.Mistakes, at(p, "mistakes")...)
		for j, m := range g.Mistakes {
			c.ruby(m.Wrong, at(p, "mistakes", j, "wrong")...)
			c.ruby(m.Right, at(p, "mistakes", j, "right")...)
			c.ruby(m.WhyVI, at(p, "mistakes", j, "why_vi")...)
		}
	}
	c.drills(l.Practice, l.Quiz)
	for part, list := range map[string][]Question{"practice": l.Practice, "quiz": l.Quiz} {
		for i, q := range list {
			shown := append([]string{q.PromptVI, q.Text, q.HintVI, q.ExplainVI}, q.Options...)
			shown = append(append(shown, q.Tokens...), q.CheckVI...)
			for _, pr := range q.Pairs {
				shown = append(shown, pr.Left, pr.Right)
			}
			for _, s := range shown {
				c.ruby(s, part, i)
			}
		}
	}
}
