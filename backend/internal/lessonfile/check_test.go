package lessonfile

import (
	"os"
	"strings"
	"testing"
)

func template(t *testing.T, language string) string {
	t.Helper()
	data, err := os.ReadFile("testdata/" + language + ".yaml")
	if err != nil {
		t.Fatal(err)
	}
	return string(data)
}

func TestCheck_Templates(t *testing.T) {
	for _, language := range []string{"en", "ja", "zh", "en-outline", "ja-outline"} {
		for _, p := range Check([]byte(template(t, language))) {
			t.Errorf("%s: %s", language, p)
		}
	}
}

func TestCheck_Invalid(t *testing.T) {
	tests := []struct {
		name, language, old, new, want string
	}{
		{"ngôn ngữ lạ", "en", "language: en", "language: fr", "language phải là"},
		{"trường lạ", "en", "goal_vi:", "goal_vn:", `trường "goal_vn" không có trong mẫu`},
		{"thiếu nguồn", "en", `  - { claim: Điều đã đối chiếu, url: "https://example.org", checked: 2026-12-23 }`, "  []", "cần ít nhất một nguồn"},
		{"tự duyệt", "en", `reviewer: ""`, "reviewer: tên người soạn", "người duyệt phải khác người soạn"},
		{"phát hành khi chưa duyệt", "en", "status: draft", "status: published", "thiếu reviewer"},
		{"phát hành khi chưa thu âm", "en", "status: draft", "status: published", "thiếu file"},
		{"âm thanh không có", "en", "audio: w-book", "audio: w-pen", `audio "w-pen" không có`},
		{"âm thanh thừa", "en", "audio: w-book", "audio: w-pen", `âm thanh "w-book" không được dùng`},
		{"âm thanh khác chữ", "en", "headword: book", "headword: pen", `chữ hiển thị là "pen"`},
		{"mục học không có", "en", "items: [this-is, book]", "items: [this-is, pen]", `mục học "pen" không có`},
		{"thiếu chỗ trống", "en", "This ____ a book.", "This is a book.", "một chỗ trống"},
		{"thẻ không khớp", "en", "order: [This, is, a, book]", "order: [This, is, book]", "order phải dùng đúng"},
		{"thẻ xếp sẵn", "en", "tokens: [book, This, a, is]", "tokens: [This, is, a, book]", "xếp sẵn"},
		{"trùng mã câu", "en", "id: q1", "id: p1", "bị trùng"},
		{"luyện tập thiếu gợi ý", "en", "    hint_vi: Gợi ý, không nói thẳng đáp án\n", "", "thiếu hint_vi"},
		{"đáp án ngoài lựa chọn", "ja", "answer: は", "answer: が", "không nằm trong các lựa chọn"},
		{"lựa chọn lặp", "ja", "options: [は, です]", "options: [は, は]", "bị lặp"},
		{"thiếu furigana", "ja", `text: "これは{本|ほん}です。", vi`, `text: "これは本です。", vi`, "thiếu furigana"},
		{"furigana không phải Kana", "ja", "これ____{本|ほん}です。", "これ____{本|hon}です。", "phải là Kana"},
		{"kana có Kanji", "ja", "kana: ほん", "kana: 本", "kana chỉ được chứa"},
		{"pinyin thiếu âm tiết", "zh", "pinyin: lǎoshī\n", "pinyin: lǎo\n", "có 1 âm tiết"},
		{"hội thoại dùng từ chưa học", "zh", "known: [你好, 好]", "known: [好]", `"你" chưa có trong`},
		{"sai tổng phút", "zh", "minutes: 10", "minutes: 12", "tổng các bước là 10"},
		{"sai thứ tự bước", "zh", "type: words", "type: listen", "đúng thứ tự"},
		{"viết chữ chỉ cần đọc", "zh", "skills: [read, write]", "skills: [read]", "không được đánh dấu write"},
		{"bản thu thiếu giấy phép", "en", `file: ""`, "file: a.mp3", "thiếu license"},
		{"chặng Kana ở tiếng Anh", "en-outline", "slug: en-a1", "kana: true, slug: en-a1", "chỉ tiếng Nhật có chặng Kana"},
		{"trùng chặng", "ja-outline", "ja-n5-chang-mau", "ja-n5-s0-kana", "bị trùng"},
		{"thiếu nhãn đề cương", "zh", "    in_syllabus: true # có trong đề cương HSK của cấp này không\n", "", "thiếu in_syllabus"},
	}
	for _, tt := range tests {
		t.Run(tt.name, func(t *testing.T) {
			base := template(t, tt.language)
			broken := strings.Replace(base, tt.old, tt.new, 1)
			if broken == base {
				t.Fatalf("mẫu không chứa %q", tt.old)
			}
			problems := Check([]byte(broken))
			for _, p := range problems {
				if strings.Contains(p.Message, tt.want) {
					return
				}
			}
			t.Errorf("không thấy lỗi %q trong %v", tt.want, problems)
		})
	}
}

func TestCheck_ReportsLine(t *testing.T) {
	base := template(t, "ja")
	line := strings.Count(base[:strings.Index(base, "answer: は")], "\n") + 1
	problems := Check([]byte(strings.Replace(base, "answer: は", "answer: が", 1)))
	if len(problems) != 1 || problems[0].Line != line {
		t.Errorf("cần đúng một lỗi ở dòng %d, nhận được %v", line, problems)
	}
}

func TestCheck_NotLesson(t *testing.T) {
	for _, data := range []string{"", "- a", "a: [", "chỉ là chữ"} {
		if len(Check([]byte(data))) == 0 {
			t.Errorf("%q phải bị từ chối", data)
		}
	}
}

func TestCountSyllables(t *testing.T) {
	for text, want := range map[string]int{"Nǐ jiào shénme míngzi?": 6, "Wǒ jiào Ruǎn Lán.": 4, "nǚ'ér": 2, "": 0} {
		if got := countSyllables(text); got != want {
			t.Errorf("%q: %d, cần %d", text, got, want)
		}
	}
}
