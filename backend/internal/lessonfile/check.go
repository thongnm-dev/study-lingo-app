package lessonfile

import (
	"bytes"
	"errors"
	"fmt"
	"io"
	"slices"
	"sort"
	"strings"

	"go.yaml.in/yaml/v3"
)

// Problem là một lỗi trong tệp, kèm dòng để người soạn tìm nhanh.
type Problem struct {
	Line    int
	Message string
}

func (p Problem) String() string { return fmt.Sprintf("dòng %d: %s", p.Line, p.Message) }

// Document là nội dung của một tệp hợp lệ. Chỉ một trường khác nil.
type Document struct {
	Outline  *Outline
	English  *EnglishLesson
	Japanese *JapaneseLesson
	Chinese  *ChineseUnit
}

// Check trả về mọi lỗi trong một tệp bài học. Danh sách rỗng nghĩa là tệp hợp lệ.
func Check(data []byte) []Problem {
	_, problems := Parse(data)
	return problems
}

// Parse đọc và kiểm tra một tệp. Chỉ dùng nội dung khi danh sách lỗi rỗng.
func Parse(data []byte) (Document, []Problem) {
	var doc Document
	var root yaml.Node
	if err := yaml.Unmarshal(data, &root); err != nil {
		return doc, []Problem{{1, "không đọc được YAML: " + err.Error()}}
	}
	if root.Kind != yaml.DocumentNode || root.Content[0].Kind != yaml.MappingNode {
		return doc, []Problem{{1, "tệp phải là các cặp tên trường và giá trị"}}
	}
	c := &checker{root: root.Content[0], items: map[string]bool{}, audio: map[string]Audio{}, used: map[string]bool{}, questions: map[string]bool{}}

	if child(c.root, "outline") != nil {
		doc.Outline = &Outline{}
		if c.decode(data, doc.Outline) {
			c.outline(*doc.Outline)
		}
		return doc, c.sorted()
	}
	language := ""
	if n := child(c.root, "language"); n != nil {
		language = n.Value
	}
	switch language {
	case "en":
		doc.English = &EnglishLesson{}
		if c.decode(data, doc.English) {
			c.header(doc.English.Header)
			c.english(*doc.English)
		}
	case "ja":
		doc.Japanese = &JapaneseLesson{}
		if c.decode(data, doc.Japanese) {
			c.header(doc.Japanese.Header)
			c.japanese(*doc.Japanese)
		}
	case "zh":
		doc.Chinese = &ChineseUnit{}
		if c.decode(data, doc.Chinese) {
			c.header(doc.Chinese.Header)
			c.chinese(*doc.Chinese)
		}
	default:
		c.add("language phải là en, ja hoặc zh", "language")
		return doc, c.problems
	}
	for i, a := range c.audioList {
		if !c.used[a.ID] {
			c.add(fmt.Sprintf("âm thanh %q không được dùng ở đâu", a.ID), "audio", i, "id")
		}
	}
	return doc, c.sorted()
}

func (c *checker) sorted() []Problem {
	sort.SliceStable(c.problems, func(i, j int) bool { return c.problems[i].Line < c.problems[j].Line })
	return c.problems
}

type checker struct {
	root      *yaml.Node
	problems  []Problem
	status    string
	items     map[string]bool
	audio     map[string]Audio
	audioList []Audio
	used      map[string]bool
	questions map[string]bool
}

func (c *checker) decode(data []byte, out any) bool {
	dec := yaml.NewDecoder(bytes.NewReader(data))
	dec.KnownFields(true)
	err := dec.Decode(out)
	if err == nil {
		if err := dec.Decode(&yaml.Node{}); !errors.Is(err, io.EOF) {
			c.add("mỗi tệp chỉ chứa một bài")
		}
		return true
	}
	var te *yaml.TypeError
	if !errors.As(err, &te) {
		c.problems = append(c.problems, Problem{1, err.Error()})
		return false
	}
	for _, e := range te.Errors {
		p := Problem{1, e}
		if n, _ := fmt.Sscanf(e, "line %d:", &p.Line); n == 1 {
			_, p.Message, _ = strings.Cut(e, ": ")
		}
		if field, _, ok := strings.Cut(strings.TrimPrefix(p.Message, "field "), " not found in type"); ok {
			p.Message = fmt.Sprintf("trường %q không có trong mẫu. Nếu đây là phần sau dấu phẩy, hãy đặt cả câu trong dấu nháy kép", field)
		}
		c.problems = append(c.problems, p)
	}
	return false
}

func child(n *yaml.Node, key string) *yaml.Node {
	if n.Kind != yaml.MappingNode {
		return nil
	}
	for i := 0; i+1 < len(n.Content); i += 2 {
		if n.Content[i].Value == key {
			return n.Content[i+1]
		}
	}
	return nil
}

// add ghi lỗi tại vị trí path. Nếu trường bị thiếu thì lấy dòng của phần chứa nó.
func (c *checker) add(message string, path ...any) {
	n := c.root
	for _, step := range path {
		var next *yaml.Node
		switch s := step.(type) {
		case string:
			next = child(n, s)
		case int:
			if n.Kind == yaml.SequenceNode && s < len(n.Content) {
				next = n.Content[s]
			}
		}
		if next == nil {
			break
		}
		n = next
	}
	c.problems = append(c.problems, Problem{n.Line, message})
}

func at(path []any, more ...any) []any { return append(slices.Clone(path), more...) }

func (c *checker) require(value, field string, path ...any) {
	if strings.TrimSpace(value) == "" {
		c.add("thiếu "+field, at(path, field)...)
	}
}

func (c *checker) oneOf(value, field string, allowed []string, path ...any) {
	if !slices.Contains(allowed, value) {
		c.add(fmt.Sprintf("%s là %q, phải là một trong: %s", field, value, strings.Join(allowed, ", ")), at(path, field)...)
	}
}

func (c *checker) item(slug string, path ...any) {
	c.require(slug, "slug", path...)
	if slug != "" && c.items[slug] {
		c.add(fmt.Sprintf("slug %q bị trùng", slug), at(path, "slug")...)
	}
	c.items[slug] = true
}

// sound kiểm tra mã âm thanh có thật và lời thu khớp với chữ trên màn hình.
func (c *checker) sound(id, text string, path ...any) {
	if id == "" {
		c.add("thiếu audio", at(path, "audio")...)
		return
	}
	a, ok := c.audio[id]
	if !ok {
		c.add(fmt.Sprintf("audio %q không có trong danh sách thu âm", id), at(path, "audio")...)
		return
	}
	c.used[id] = true
	if text != "" && a.Text != text {
		c.add(fmt.Sprintf("audio %q đọc %q, nhưng chữ hiển thị là %q", id, a.Text, text), at(path, "audio")...)
	}
}

func (c *checker) header(h Header) {
	c.status = h.Status
	if h.Schema != 1 {
		c.add("schema phải là 1", "schema")
	}
	c.require(h.Slug, "slug")
	c.require(h.Level, "level")
	c.require(h.Framework.Code, "code", "framework")
	c.require(h.Framework.Version, "version", "framework")
	c.require(h.TitleVI, "title_vi")
	c.require(h.GoalVI, "goal_vi")
	if h.Minutes <= 0 {
		c.add("minutes phải lớn hơn 0", "minutes")
	}
	c.review(h.Status, h.Author, h.Reviewer)
	if slices.Contains(h.Requires, h.Slug) {
		c.add("bài không thể cần chính nó", "requires")
	}
	if len(h.Sources) == 0 {
		c.add("cần ít nhất một nguồn đối chiếu trình độ", "sources")
	}
	for i, s := range h.Sources {
		c.require(s.Claim, "claim", "sources", i)
		c.require(s.URL, "url", "sources", i)
		c.require(s.Checked, "checked", "sources", i)
	}
	c.audioList = h.Audio
	for i, a := range h.Audio {
		c.require(a.ID, "id", "audio", i)
		c.require(a.Text, "text", "audio", i)
		c.require(a.Voice, "voice", "audio", i)
		if _, dup := c.audio[a.ID]; dup {
			c.add(fmt.Sprintf("mã âm thanh %q bị trùng", a.ID), "audio", i, "id")
		}
		c.audio[a.ID] = a
		if h.Status == "published" {
			c.require(a.File, "file", "audio", i)
		}
		if a.File != "" {
			c.require(a.License, "license", "audio", i)
		}
	}
}

func (c *checker) review(status, author, reviewer string) {
	c.require(author, "author")
	c.oneOf(status, "status", []string{"draft", "in_review", "published"})
	if reviewer != "" && strings.EqualFold(strings.TrimSpace(reviewer), strings.TrimSpace(author)) {
		c.add("người duyệt phải khác người soạn", "reviewer")
	}
	if status == "published" {
		c.require(reviewer, "reviewer")
	}
}

// outline kiểm tra danh sách chương hoặc chặng.
func (c *checker) outline(o Outline) {
	c.oneOf(o.Language, "outline", []string{"en", "ja"})
	if o.Schema != 1 {
		c.add("schema phải là 1", "schema")
	}
	c.require(o.Level, "level")
	c.review(o.Status, o.Author, o.Reviewer)
	if len(o.Groups) == 0 {
		c.add("cần ít nhất một chương hoặc chặng", "groups")
	}
	for i, g := range o.Groups {
		c.item(g.Slug, "groups", i)
		c.require(g.TitleVI, "title_vi", "groups", i)
		c.require(g.GoalVI, "goal_vi", "groups", i)
		if g.Kana && o.Language != "ja" {
			c.add("chỉ tiếng Nhật có chặng Kana", "groups", i, "kana")
		}
	}
}

var skills = []string{"listening", "speaking", "reading", "writing", "grammar", "vocabulary", "script", "sound"}

// question kiểm tra một câu theo các dạng mà ngôn ngữ đó cho phép.
func (c *checker) question(q Question, types []string, path ...any) {
	c.require(q.ID, "id", path...)
	if c.questions[q.ID] {
		c.add(fmt.Sprintf("mã câu %q bị trùng", q.ID), at(path, "id")...)
	}
	c.questions[q.ID] = true
	c.oneOf(q.Skill, "skill", skills, path...)
	c.oneOf(q.Type, "type", types, path...)
	c.require(q.PromptVI, "prompt_vi", path...)
	if len(q.Items) == 0 {
		c.add("câu hỏi phải gắn với ít nhất một mục học", at(path, "items")...)
	}
	for i, slug := range q.Items {
		if !c.items[slug] {
			c.add(fmt.Sprintf("mục học %q không có trong bài", slug), at(path, "items", i)...)
		}
	}
	if q.Audio != "" {
		c.sound(q.Audio, "", path...)
	} else if q.Skill == "listening" || q.Type == "speak" || q.Type == "tone" {
		c.add("câu này cần audio", path...)
	}

	switch q.Type {
	case "choice", "tone":
		if len(q.Options) < 2 {
			c.add("cần ít nhất hai lựa chọn", at(path, "options")...)
		}
		if dup, ok := duplicate(q.Options); ok {
			c.add(fmt.Sprintf("lựa chọn %q bị lặp", dup), at(path, "options")...)
		}
		if !slices.Contains(q.Options, q.Answer) {
			c.add(fmt.Sprintf("đáp án %q không nằm trong các lựa chọn", q.Answer), at(path, "answer")...)
		}
	case "fill":
		if strings.Count(q.Text, "____") != 1 {
			c.add("text phải có đúng một chỗ trống ____", at(path, "text")...)
		}
		if len(q.Accept) == 0 {
			c.add("cần ít nhất một đáp án trong accept", at(path, "accept")...)
		}
	case "match":
		var left, right []string
		for _, p := range q.Pairs {
			left, right = append(left, p.Left), append(right, p.Right)
		}
		if len(q.Pairs) < 2 {
			c.add("cần ít nhất hai cặp", at(path, "pairs")...)
		}
		for _, side := range [][]string{left, right} {
			if dup, ok := duplicate(side); ok {
				c.add(fmt.Sprintf("%q xuất hiện ở hai cặp nên có nhiều đáp án đúng", dup), at(path, "pairs")...)
			}
			if slices.Contains(side, "") {
				c.add("mỗi cặp cần đủ hai vế", at(path, "pairs")...)
			}
		}
	case "order":
		a, b := slices.Clone(q.Tokens), slices.Clone(q.Order)
		slices.Sort(a)
		slices.Sort(b)
		switch {
		case len(a) < 2 || !slices.Equal(a, b):
			c.add("order phải dùng đúng các thẻ trong tokens", at(path, "order")...)
		case slices.Equal(q.Tokens, q.Order):
			c.add("tokens đang xếp sẵn đúng thứ tự, cần đảo lại", at(path, "tokens")...)
		}
	case "speak":
		if len(q.CheckVI) == 0 {
			c.add("câu nói cần check_vi để người học tự đánh giá", at(path, "check_vi")...)
		}
		return
	case "write_hanzi":
		return
	}
	c.require(q.ExplainVI, "explain_vi", path...)
}

func duplicate(list []string) (string, bool) {
	seen := map[string]bool{}
	for _, s := range list {
		if seen[s] {
			return s, true
		}
		seen[s] = true
	}
	return "", false
}

// drills kiểm tra phần luyện có gợi ý và phần quiz không gợi ý của bài tiếng Anh và tiếng Nhật.
func (c *checker) drills(practice, quiz []Question) {
	types := []string{"choice", "fill", "match", "order", "speak"}
	if len(practice) == 0 {
		c.add("bài cần phần practice", "practice")
	}
	if len(quiz) == 0 {
		c.add("bài cần phần quiz", "quiz")
	}
	for i, q := range practice {
		c.question(q, types, "practice", i)
		if q.Type != "speak" {
			c.require(q.HintVI, "hint_vi", "practice", i)
		}
	}
	for i, q := range quiz {
		c.question(q, types, "quiz", i)
		if q.HintVI != "" {
			c.add("quiz không có gợi ý, bỏ hint_vi", "quiz", i, "hint_vi")
		}
		if q.Type == "speak" {
			c.add("câu nói tự đánh giá nên không đặt trong quiz", "quiz", i, "type")
		}
	}
}

func (c *checker) mistakes(list []Mistake, path ...any) {
	for i, m := range list {
		c.require(m.Wrong, "wrong", at(path, i)...)
		c.require(m.Right, "right", at(path, i)...)
		c.require(m.WhyVI, "why_vi", at(path, i)...)
	}
}
