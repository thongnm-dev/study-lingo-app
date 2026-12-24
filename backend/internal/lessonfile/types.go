// Package lessonfile đọc và kiểm tra tệp bài học do giáo viên soạn.
//
// Ba ngôn ngữ dùng chung phần đầu tệp và khung câu hỏi. Cấu trúc bài là ba kiểu riêng.
package lessonfile

// Header là phần đầu chung của mọi tệp bài học.
type Header struct {
	Schema      int       `yaml:"schema"`
	Language    string    `yaml:"language"`
	Slug        string    `yaml:"slug"`
	Level       string    `yaml:"level"`
	Framework   Framework `yaml:"framework"`
	TitleVI     string    `yaml:"title_vi"`
	GoalVI      string    `yaml:"goal_vi"`
	Minutes     int       `yaml:"minutes"`
	Status      string    `yaml:"status"`
	Author      string    `yaml:"author"`
	Reviewer    string    `yaml:"reviewer"`
	Requires    []string  `yaml:"requires"`
	Sources     []Source  `yaml:"sources"`
	Assumptions []string  `yaml:"assumptions"`
	Audio       []Audio   `yaml:"audio"`
}

// Outline là danh sách chương tiếng Anh hoặc chặng tiếng Nhật của một cấp, theo đúng thứ tự học.
// Tiếng Trung không cần vì mỗi bài khóa đã là một nhóm.
type Outline struct {
	Schema   int     `yaml:"schema"`
	Language string  `yaml:"outline"`
	Level    string  `yaml:"level"`
	Status   string  `yaml:"status"`
	Author   string  `yaml:"author"`
	Reviewer string  `yaml:"reviewer"`
	Groups   []Group `yaml:"groups"`
}

// Group là một chương hoặc một chặng.
type Group struct {
	Slug    string `yaml:"slug"`
	TitleVI string `yaml:"title_vi"`
	GoalVI  string `yaml:"goal_vi"`
	Kana    bool   `yaml:"kana"`
}

// Framework là chuẩn trình độ của bài.
type Framework struct {
	Code    string `yaml:"code"`
	Version string `yaml:"version"`
}

// Source là nguồn đối chiếu trình độ.
type Source struct {
	Claim   string `yaml:"claim"`
	URL     string `yaml:"url"`
	Checked string `yaml:"checked"`
}

// Audio là một câu cần thu âm.
type Audio struct {
	ID      string `yaml:"id"`
	Text    string `yaml:"text"`
	Voice   string `yaml:"voice"`
	File    string `yaml:"file"`
	License string `yaml:"license"`
}

// Example là câu ví dụ tiếng Anh hoặc tiếng Nhật.
type Example struct {
	Text  string `yaml:"text"`
	VI    string `yaml:"vi"`
	Audio string `yaml:"audio"`
}

// Mistake là một lỗi hay gặp.
type Mistake struct {
	Wrong string `yaml:"wrong"`
	Right string `yaml:"right"`
	WhyVI string `yaml:"why_vi"`
}

// Question là một câu luyện tập hoặc kiểm tra.
type Question struct {
	ID        string   `yaml:"id"`
	Skill     string   `yaml:"skill"`
	Type      string   `yaml:"type"`
	Items     []string `yaml:"items"`
	PromptVI  string   `yaml:"prompt_vi"`
	Text      string   `yaml:"text"`
	Audio     string   `yaml:"audio"`
	Options   []string `yaml:"options"`
	Answer    string   `yaml:"answer"`
	Accept    []string `yaml:"accept"`
	Pairs     []Pair   `yaml:"pairs"`
	Tokens    []string `yaml:"tokens"`
	Order     []string `yaml:"order"`
	Hanzi     string   `yaml:"hanzi"`
	CheckVI   []string `yaml:"check_vi"`
	HintVI    string   `yaml:"hint_vi"`
	ExplainVI string   `yaml:"explain_vi"`
}

// Pair là một cặp của câu nối.
type Pair struct {
	Left  string `yaml:"left"`
	Right string `yaml:"right"`
}

// EnglishLesson là một bài tiếng Anh.
type EnglishLesson struct {
	Header     `yaml:",inline"`
	Chapter    string           `yaml:"chapter"`
	Ordinal    int              `yaml:"ordinal"`
	LessonType string           `yaml:"lesson_type"`
	Vocab      []EnglishVocab   `yaml:"vocab"`
	Grammar    []EnglishGrammar `yaml:"grammar"`
	Practice   []Question       `yaml:"practice"`
	Quiz       []Question       `yaml:"quiz"`
}

// EnglishVocab là một từ tiếng Anh.
type EnglishVocab struct {
	Slug     string    `yaml:"slug"`
	Headword string    `yaml:"headword"`
	POS      string    `yaml:"pos"`
	IPAUS    string    `yaml:"ipa_us"`
	IPAUK    string    `yaml:"ipa_uk"`
	VI       string    `yaml:"vi"`
	Audio    string    `yaml:"audio"`
	Examples []Example `yaml:"examples"`
}

// EnglishGrammar là một điểm ngữ pháp tiếng Anh.
type EnglishGrammar struct {
	Slug          string    `yaml:"slug"`
	TitleVI       string    `yaml:"title_vi"`
	Category      string    `yaml:"category"`
	Formula       []string  `yaml:"formula"`
	UsageVI       string    `yaml:"usage_vi"`
	ExplanationVI string    `yaml:"explanation_vi"`
	Examples      []Example `yaml:"examples"`
	Mistakes      []Mistake `yaml:"mistakes"`
}

// JapaneseLesson là một bài tiếng Nhật.
type JapaneseLesson struct {
	Header   `yaml:",inline"`
	Stage    string            `yaml:"stage"`
	Track    string            `yaml:"track"`
	Ordinal  int               `yaml:"ordinal"`
	Kana     []JapaneseKana    `yaml:"kana"`
	Kanji    []JapaneseKanji   `yaml:"kanji"`
	Vocab    []JapaneseVocab   `yaml:"vocab"`
	Grammar  []JapaneseGrammar `yaml:"grammar"`
	Practice []Question        `yaml:"practice"`
	Quiz     []Question        `yaml:"quiz"`
}

// JapaneseKana là một chữ Kana.
type JapaneseKana struct {
	Slug       string `yaml:"slug"`
	Script     string `yaml:"script"`
	Symbol     string `yaml:"symbol"`
	Romaji     string `yaml:"romaji"`
	Audio      string `yaml:"audio"`
	MnemonicVI string `yaml:"mnemonic_vi"`
}

// JapaneseKanji là một chữ Kanji.
type JapaneseKanji struct {
	Slug        string   `yaml:"slug"`
	Symbol      string   `yaml:"symbol"`
	VI          string   `yaml:"vi"`
	HanViet     string   `yaml:"han_viet"`
	Radical     string   `yaml:"radical"`
	StrokeCount int      `yaml:"stroke_count"`
	On          []string `yaml:"on"`
	Kun         []string `yaml:"kun"`
}

// JapaneseVocab là một từ tiếng Nhật.
type JapaneseVocab struct {
	Slug        string    `yaml:"slug"`
	Written     string    `yaml:"written"`
	Kana        string    `yaml:"kana"`
	POS         string    `yaml:"pos"`
	PitchAccent *int      `yaml:"pitch_accent"`
	HanViet     string    `yaml:"han_viet"`
	VI          string    `yaml:"vi"`
	Audio       string    `yaml:"audio"`
	Examples    []Example `yaml:"examples"`
}

// JapaneseGrammar là một mẫu câu tiếng Nhật.
type JapaneseGrammar struct {
	Slug          string    `yaml:"slug"`
	Pattern       string    `yaml:"pattern"`
	VI            string    `yaml:"vi"`
	Connection    []string  `yaml:"connection"`
	Politeness    string    `yaml:"politeness"`
	ExplanationVI string    `yaml:"explanation_vi"`
	Examples      []Example `yaml:"examples"`
	Mistakes      []Mistake `yaml:"mistakes"`
}

// ChineseUnit là một bài khóa tiếng Trung đủ năm bước.
type ChineseUnit struct {
	Header   `yaml:",inline"`
	Ordinal  int              `yaml:"ordinal"`
	Dialogue []ChineseLine    `yaml:"dialogue"`
	Known    []string         `yaml:"known"`
	Names    []string         `yaml:"names"`
	Vocab    []ChineseVocab   `yaml:"vocab"`
	Grammar  []ChineseGrammar `yaml:"grammar"`
	Hanzi    []ChineseHanzi   `yaml:"hanzi"`
	Steps    []ChineseStep    `yaml:"steps"`
}

// ChineseLine là một câu thoại.
type ChineseLine struct {
	Speaker string `yaml:"speaker"`
	Text    string `yaml:"text"`
	Pinyin  string `yaml:"pinyin"`
	VI      string `yaml:"vi"`
	Audio   string `yaml:"audio"`
}

// ChineseExample là câu ví dụ tiếng Trung kèm pinyin.
type ChineseExample struct {
	Text   string `yaml:"text"`
	Pinyin string `yaml:"pinyin"`
	VI     string `yaml:"vi"`
	Audio  string `yaml:"audio"`
}

// ChineseVocab là một từ tiếng Trung.
type ChineseVocab struct {
	Slug       string           `yaml:"slug"`
	Simplified string           `yaml:"simplified"`
	Pinyin     string           `yaml:"pinyin"`
	HanViet    string           `yaml:"han_viet"`
	POS        string           `yaml:"pos"`
	InSyllabus *bool            `yaml:"in_syllabus"`
	VI         string           `yaml:"vi"`
	Audio      string           `yaml:"audio"`
	Examples   []ChineseExample `yaml:"examples"`
}

// ChineseGrammar là một mẫu câu tiếng Trung.
type ChineseGrammar struct {
	Slug          string           `yaml:"slug"`
	Pattern       string           `yaml:"pattern"`
	WordOrder     []string         `yaml:"word_order"`
	ContrastVI    string           `yaml:"contrast_vi"`
	ExplanationVI string           `yaml:"explanation_vi"`
	Examples      []ChineseExample `yaml:"examples"`
	Mistakes      []Mistake        `yaml:"mistakes"`
}

// ChineseHanzi là một Hán tự.
type ChineseHanzi struct {
	Slug        string   `yaml:"slug"`
	Simplified  string   `yaml:"simplified"`
	Pinyin      string   `yaml:"pinyin"`
	HanViet     string   `yaml:"han_viet"`
	VI          string   `yaml:"vi"`
	Radical     string   `yaml:"radical"`
	StrokeCount int      `yaml:"stroke_count"`
	Skills      []string `yaml:"skills"`
	MnemonicVI  string   `yaml:"mnemonic_vi"`
}

// ChineseStep là một trong năm bước của bài khóa.
type ChineseStep struct {
	Type      string     `yaml:"type"`
	Minutes   int        `yaml:"minutes"`
	IntroVI   string     `yaml:"intro_vi"`
	Questions []Question `yaml:"questions"`
}
