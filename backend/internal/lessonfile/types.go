// Package lessonfile đọc và kiểm tra tệp bài học do giáo viên soạn.
//
// Ba ngôn ngữ dùng chung phần đầu tệp và khung câu hỏi. Cấu trúc bài là ba kiểu riêng.
package lessonfile

type header struct {
	Schema      int       `yaml:"schema"`
	Language    string    `yaml:"language"`
	Slug        string    `yaml:"slug"`
	Level       string    `yaml:"level"`
	Framework   framework `yaml:"framework"`
	TitleVI     string    `yaml:"title_vi"`
	GoalVI      string    `yaml:"goal_vi"`
	Minutes     int       `yaml:"minutes"`
	Status      string    `yaml:"status"`
	Author      string    `yaml:"author"`
	Reviewer    string    `yaml:"reviewer"`
	Requires    []string  `yaml:"requires"`
	Sources     []source  `yaml:"sources"`
	Assumptions []string  `yaml:"assumptions"`
	Audio       []audio   `yaml:"audio"`
}

type framework struct {
	Code    string `yaml:"code"`
	Version string `yaml:"version"`
}

type source struct {
	Claim   string `yaml:"claim"`
	URL     string `yaml:"url"`
	Checked string `yaml:"checked"`
}

type audio struct {
	ID      string `yaml:"id"`
	Text    string `yaml:"text"`
	Voice   string `yaml:"voice"`
	File    string `yaml:"file"`
	License string `yaml:"license"`
}

type example struct {
	Text  string `yaml:"text"`
	VI    string `yaml:"vi"`
	Audio string `yaml:"audio"`
}

type mistake struct {
	Wrong string `yaml:"wrong"`
	Right string `yaml:"right"`
	WhyVI string `yaml:"why_vi"`
}

type question struct {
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
	Pairs     []pair   `yaml:"pairs"`
	Tokens    []string `yaml:"tokens"`
	Order     []string `yaml:"order"`
	Hanzi     string   `yaml:"hanzi"`
	CheckVI   []string `yaml:"check_vi"`
	HintVI    string   `yaml:"hint_vi"`
	ExplainVI string   `yaml:"explain_vi"`
}

type pair struct {
	Left  string `yaml:"left"`
	Right string `yaml:"right"`
}

type enLesson struct {
	header     `yaml:",inline"`
	Chapter    string      `yaml:"chapter"`
	Ordinal    int         `yaml:"ordinal"`
	LessonType string      `yaml:"lesson_type"`
	Vocab      []enVocab   `yaml:"vocab"`
	Grammar    []enGrammar `yaml:"grammar"`
	Practice   []question  `yaml:"practice"`
	Quiz       []question  `yaml:"quiz"`
}

type enVocab struct {
	Slug     string    `yaml:"slug"`
	Headword string    `yaml:"headword"`
	POS      string    `yaml:"pos"`
	IPAUS    string    `yaml:"ipa_us"`
	IPAUK    string    `yaml:"ipa_uk"`
	VI       string    `yaml:"vi"`
	Audio    string    `yaml:"audio"`
	Examples []example `yaml:"examples"`
}

type enGrammar struct {
	Slug          string    `yaml:"slug"`
	TitleVI       string    `yaml:"title_vi"`
	Category      string    `yaml:"category"`
	Formula       []string  `yaml:"formula"`
	UsageVI       string    `yaml:"usage_vi"`
	ExplanationVI string    `yaml:"explanation_vi"`
	Examples      []example `yaml:"examples"`
	Mistakes      []mistake `yaml:"mistakes"`
}

type jaLesson struct {
	header   `yaml:",inline"`
	Stage    string      `yaml:"stage"`
	Track    string      `yaml:"track"`
	Ordinal  int         `yaml:"ordinal"`
	Kana     []jaKana    `yaml:"kana"`
	Kanji    []jaKanji   `yaml:"kanji"`
	Vocab    []jaVocab   `yaml:"vocab"`
	Grammar  []jaGrammar `yaml:"grammar"`
	Practice []question  `yaml:"practice"`
	Quiz     []question  `yaml:"quiz"`
}

type jaKana struct {
	Slug       string `yaml:"slug"`
	Script     string `yaml:"script"`
	Symbol     string `yaml:"symbol"`
	Romaji     string `yaml:"romaji"`
	Audio      string `yaml:"audio"`
	MnemonicVI string `yaml:"mnemonic_vi"`
}

type jaKanji struct {
	Slug        string   `yaml:"slug"`
	Symbol      string   `yaml:"symbol"`
	VI          string   `yaml:"vi"`
	HanViet     string   `yaml:"han_viet"`
	Radical     string   `yaml:"radical"`
	StrokeCount int      `yaml:"stroke_count"`
	On          []string `yaml:"on"`
	Kun         []string `yaml:"kun"`
}

type jaVocab struct {
	Slug        string    `yaml:"slug"`
	Written     string    `yaml:"written"`
	Kana        string    `yaml:"kana"`
	POS         string    `yaml:"pos"`
	PitchAccent *int      `yaml:"pitch_accent"`
	HanViet     string    `yaml:"han_viet"`
	VI          string    `yaml:"vi"`
	Audio       string    `yaml:"audio"`
	Examples    []example `yaml:"examples"`
}

type jaGrammar struct {
	Slug          string    `yaml:"slug"`
	Pattern       string    `yaml:"pattern"`
	VI            string    `yaml:"vi"`
	Connection    []string  `yaml:"connection"`
	Politeness    string    `yaml:"politeness"`
	ExplanationVI string    `yaml:"explanation_vi"`
	Examples      []example `yaml:"examples"`
	Mistakes      []mistake `yaml:"mistakes"`
}

type zhUnit struct {
	header   `yaml:",inline"`
	Ordinal  int         `yaml:"ordinal"`
	Dialogue []zhLine    `yaml:"dialogue"`
	Known    []string    `yaml:"known"`
	Names    []string    `yaml:"names"`
	Vocab    []zhVocab   `yaml:"vocab"`
	Grammar  []zhGrammar `yaml:"grammar"`
	Hanzi    []zhHanzi   `yaml:"hanzi"`
	Steps    []zhStep    `yaml:"steps"`
}

type zhLine struct {
	Speaker string `yaml:"speaker"`
	Text    string `yaml:"text"`
	Pinyin  string `yaml:"pinyin"`
	VI      string `yaml:"vi"`
	Audio   string `yaml:"audio"`
}

type zhExample struct {
	Text   string `yaml:"text"`
	Pinyin string `yaml:"pinyin"`
	VI     string `yaml:"vi"`
	Audio  string `yaml:"audio"`
}

type zhVocab struct {
	Slug       string      `yaml:"slug"`
	Simplified string      `yaml:"simplified"`
	Pinyin     string      `yaml:"pinyin"`
	HanViet    string      `yaml:"han_viet"`
	POS        string      `yaml:"pos"`
	InSyllabus *bool       `yaml:"in_syllabus"`
	VI         string      `yaml:"vi"`
	Audio      string      `yaml:"audio"`
	Examples   []zhExample `yaml:"examples"`
}

type zhGrammar struct {
	Slug          string      `yaml:"slug"`
	Pattern       string      `yaml:"pattern"`
	WordOrder     []string    `yaml:"word_order"`
	ContrastVI    string      `yaml:"contrast_vi"`
	ExplanationVI string      `yaml:"explanation_vi"`
	Examples      []zhExample `yaml:"examples"`
	Mistakes      []mistake   `yaml:"mistakes"`
}

type zhHanzi struct {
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

type zhStep struct {
	Type      string     `yaml:"type"`
	Minutes   int        `yaml:"minutes"`
	IntroVI   string     `yaml:"intro_vi"`
	Questions []question `yaml:"questions"`
}
