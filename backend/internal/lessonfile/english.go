package lessonfile

func (c *checker) english(l EnglishLesson) {
	c.require(l.Chapter, "chapter")
	if l.Ordinal <= 0 {
		c.add("ordinal phải lớn hơn 0", "ordinal")
	}
	c.oneOf(l.LessonType, "lesson_type", []string{"vocabulary", "grammar", "listening", "speaking", "reading", "writing", "level_test"})
	if l.LessonType == "grammar" && len(l.Grammar) == 0 {
		c.add("bài ngữ pháp cần phần grammar", "grammar")
	}
	if l.LessonType == "vocabulary" && len(l.Vocab) == 0 {
		c.add("bài từ vựng cần phần vocab", "vocab")
	}
	examples := func(list []Example, path ...any) {
		if len(list) == 0 {
			c.add("cần ít nhất một ví dụ", at(path, "examples")...)
		}
		for i, e := range list {
			p := at(path, "examples", i)
			c.require(e.Text, "text", p...)
			c.require(e.VI, "vi", p...)
			c.sound(e.Audio, e.Text, p...)
		}
	}
	for i, v := range l.Vocab {
		p := []any{"vocab", i}
		c.item(v.Slug, p...)
		c.require(v.Headword, "headword", p...)
		c.require(v.POS, "pos", p...)
		c.require(v.IPAUS, "ipa_us", p...)
		c.require(v.VI, "vi", p...)
		c.sound(v.Audio, v.Headword, p...)
		examples(v.Examples, p...)
	}
	for i, g := range l.Grammar {
		p := []any{"grammar", i}
		c.item(g.Slug, p...)
		c.require(g.TitleVI, "title_vi", p...)
		c.require(g.Category, "category", p...)
		c.require(g.UsageVI, "usage_vi", p...)
		c.require(g.ExplanationVI, "explanation_vi", p...)
		if len(g.Formula) == 0 {
			c.add("thiếu formula", at(p, "formula")...)
		}
		examples(g.Examples, p...)
		c.mistakes(g.Mistakes, at(p, "mistakes")...)
	}
	c.drills(l.Practice, l.Quiz)
}
