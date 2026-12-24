package lessonfile

import (
	"fmt"
	"slices"
	"strings"
	"unicode"
	"unicode/utf8"
)

var zhSteps = []string{"listen", "words", "patterns", "hanzi", "retell"}

func countHan(s string) int {
	n := 0
	for _, r := range s {
		if unicode.Is(unicode.Han, r) {
			n++
		}
	}
	return n
}

// countSyllables đếm số cụm nguyên âm, vì mỗi âm tiết Pinyin có đúng một cụm.
// Hai cụm nguyên âm liền nhau phải tách bằng khoảng trắng hoặc dấu ' theo quy tắc chính tả Pinyin.
func countSyllables(s string) int {
	n, inVowel := 0, false
	for _, r := range strings.ToLower(s) {
		vowel := strings.ContainsRune("aāáǎàeēéěèiīíǐìoōóǒòuūúǔùüǖǘǚǜ", r)
		if vowel && !inVowel {
			n++
		}
		inVowel = vowel
	}
	return n
}

func (c *checker) pinyin(text, pinyin string, path ...any) {
	c.require(pinyin, "pinyin", path...)
	if pinyin == "" {
		return
	}
	if han, got := countHan(text), countSyllables(pinyin); han != got {
		c.add(fmt.Sprintf("%q có %d chữ nhưng pinyin %q có %d âm tiết", text, han, pinyin, got), at(path, "pinyin")...)
	}
}

func (c *checker) chinese(u ChineseUnit) {
	if u.Ordinal <= 0 {
		c.add("ordinal phải lớn hơn 0", "ordinal")
	}
	if len(u.Dialogue) < 2 {
		c.add("bài khóa cần hội thoại ít nhất hai câu", "dialogue")
	}

	words := append(slices.Clone(u.Known), u.Names...)
	for _, v := range u.Vocab {
		words = append(words, v.Simplified)
	}
	for i, l := range u.Dialogue {
		p := []any{"dialogue", i}
		c.require(l.Speaker, "speaker", p...)
		c.require(l.VI, "vi", p...)
		c.pinyin(l.Text, l.Pinyin, p...)
		c.sound(l.Audio, l.Text, p...)
		if rest := uncovered(l.Text, words); rest != "" {
			c.add(fmt.Sprintf("%q chưa có trong vocab, known hoặc names", rest), at(p, "text")...)
		}
	}

	examples := func(list []ChineseExample, path ...any) {
		if len(list) == 0 {
			c.add("cần ít nhất một ví dụ", at(path, "examples")...)
		}
		for i, e := range list {
			p := at(path, "examples", i)
			c.require(e.Text, "text", p...)
			c.require(e.VI, "vi", p...)
			c.pinyin(e.Text, e.Pinyin, p...)
			c.sound(e.Audio, e.Text, p...)
			if rest := uncovered(e.Text, words); rest != "" {
				c.add(fmt.Sprintf("%q chưa có trong vocab, known hoặc names", rest), at(p, "text")...)
			}
		}
	}
	for i, v := range u.Vocab {
		p := []any{"vocab", i}
		c.item(v.Slug, p...)
		c.require(v.Simplified, "simplified", p...)
		c.require(v.POS, "pos", p...)
		c.require(v.VI, "vi", p...)
		c.require(v.HanViet, "han_viet", p...)
		c.pinyin(v.Simplified, v.Pinyin, p...)
		c.sound(v.Audio, v.Simplified, p...)
		if v.InSyllabus == nil {
			c.add("thiếu in_syllabus: từ này có trong đề cương HSK của cấp không?", p...)
		}
		examples(v.Examples, p...)
	}
	for i, g := range u.Grammar {
		p := []any{"grammar", i}
		c.item(g.Slug, p...)
		c.require(g.Pattern, "pattern", p...)
		c.require(g.ExplanationVI, "explanation_vi", p...)
		if len(g.WordOrder) == 0 {
			c.add("thiếu word_order", at(p, "word_order")...)
		}
		examples(g.Examples, p...)
		c.mistakes(g.Mistakes, at(p, "mistakes")...)
	}
	writable := map[string]bool{}
	for i, h := range u.Hanzi {
		p := []any{"hanzi", i}
		c.item(h.Slug, p...)
		if utf8.RuneCountInString(h.Simplified) != 1 || !hasHan(h.Simplified) {
			c.add("simplified phải là một Hán tự", at(p, "simplified")...)
		}
		c.require(h.VI, "vi", p...)
		c.require(h.HanViet, "han_viet", p...)
		c.require(h.Radical, "radical", p...)
		c.pinyin(h.Simplified, h.Pinyin, p...)
		if h.StrokeCount <= 0 {
			c.add("stroke_count phải lớn hơn 0", at(p, "stroke_count")...)
		}
		if len(h.Skills) == 0 {
			c.add("thiếu skills: chữ này cần read, write hay cả hai?", p...)
		}
		for j, s := range h.Skills {
			if s != "read" && s != "write" {
				c.add("skills chỉ nhận read và write", at(p, "skills", j)...)
			}
		}
		writable[h.Simplified] = slices.Contains(h.Skills, "write")
		if !slices.ContainsFunc(u.Vocab, func(v ChineseVocab) bool { return strings.Contains(v.Simplified, h.Simplified) }) {
			c.add(fmt.Sprintf("chữ %q không nằm trong từ mới nào của bài", h.Simplified), at(p, "simplified")...)
		}
	}

	var order []string
	total := 0
	for i, s := range u.Steps {
		order = append(order, s.Type)
		total += s.Minutes
		p := []any{"steps", i}
		c.require(s.IntroVI, "intro_vi", p...)
		if s.Minutes <= 0 {
			c.add("minutes phải lớn hơn 0", at(p, "minutes")...)
		}
		if len(s.Questions) == 0 {
			c.add("bước cần ít nhất một câu", at(p, "questions")...)
		}
		for j, q := range s.Questions {
			qp := at(p, "questions", j)
			c.question(q, []string{"choice", "tone", "fill", "match", "order", "speak", "write_hanzi"}, qp...)
			if q.Type == "write_hanzi" && !writable[q.Hanzi] {
				c.add(fmt.Sprintf("chữ %q không được đánh dấu write trong phần hanzi", q.Hanzi), at(qp, "hanzi")...)
			}
		}
	}
	if u.Minutes != total {
		c.add(fmt.Sprintf("minutes là %d nhưng tổng các bước là %d", u.Minutes, total), "minutes")
	}
	if !slices.Equal(order, zhSteps) {
		c.add("steps phải gồm đủ và đúng thứ tự: "+strings.Join(zhSteps, ", "), "steps")
	}
}

// uncovered trả về các Hán tự còn lại sau khi bỏ mọi từ đã biết, từ dài trước.
func uncovered(text string, words []string) string {
	sorted := slices.Clone(words)
	slices.SortFunc(sorted, func(a, b string) int { return len(b) - len(a) })
	for _, w := range sorted {
		if w != "" {
			text = strings.ReplaceAll(text, w, " ")
		}
	}
	return strings.Map(func(r rune) rune {
		if unicode.Is(unicode.Han, r) {
			return r
		}
		return -1
	}, text)
}
