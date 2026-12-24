package service

import "strings"

var romaji = map[rune]string{
	'あ': "a", 'い': "i", 'う': "u", 'え': "e", 'お': "o",
	'か': "ka", 'き': "ki", 'く': "ku", 'け': "ke", 'こ': "ko",
	'が': "ga", 'ぎ': "gi", 'ぐ': "gu", 'げ': "ge", 'ご': "go",
	'さ': "sa", 'し': "shi", 'す': "su", 'せ': "se", 'そ': "so",
	'ざ': "za", 'じ': "ji", 'ず': "zu", 'ぜ': "ze", 'ぞ': "zo",
	'た': "ta", 'ち': "chi", 'つ': "tsu", 'て': "te", 'と': "to",
	'だ': "da", 'ぢ': "ji", 'づ': "zu", 'で': "de", 'ど': "do",
	'な': "na", 'に': "ni", 'ぬ': "nu", 'ね': "ne", 'の': "no",
	'は': "ha", 'ひ': "hi", 'ふ': "fu", 'へ': "he", 'ほ': "ho",
	'ば': "ba", 'び': "bi", 'ぶ': "bu", 'べ': "be", 'ぼ': "bo",
	'ぱ': "pa", 'ぴ': "pi", 'ぷ': "pu", 'ぺ': "pe", 'ぽ': "po",
	'ま': "ma", 'み': "mi", 'む': "mu", 'め': "me", 'も': "mo",
	'ら': "ra", 'り': "ri", 'る': "ru", 'れ': "re", 'ろ': "ro",
	'や': "ya", 'ゆ': "yu", 'よ': "yo", 'わ': "wa", 'を': "wo", 'ん': "n", 'ゔ': "vu",
	'ぁ': "a", 'ぃ': "i", 'ぅ': "u", 'ぇ': "e", 'ぉ': "o",
}

var glides = map[rune]string{'ゃ': "a", 'ゅ': "u", 'ょ': "o"}

// Romaji phiên Kana sang chữ Latinh theo Hepburn, chỉ dùng để tìm kiếm. Ký tự khác Kana được giữ nguyên.
func Romaji(kana string) string {
	var out []byte
	double := false
	for _, r := range kana {
		if r >= 'ァ' && r <= 'ヴ' {
			r -= 'ァ' - 'ぁ'
		}
		if r == 'っ' {
			double = true
			continue
		}
		text := string(r)
		if latin, ok := romaji[r]; ok {
			text = latin
		}
		if vowel, ok := glides[r]; ok && len(out) > 1 && out[len(out)-1] == 'i' {
			// きゃ thành kya, しゃ thành sha.
			out = out[:len(out)-1]
			if last := string(out); !strings.HasSuffix(last, "sh") && !strings.HasSuffix(last, "ch") && !strings.HasSuffix(last, "j") {
				out = append(out, 'y')
			}
			text = vowel
		}
		if r == 'ー' {
			// Tìm "koohii" hay "kohi" đều có người gõ; bỏ dấu kéo dài cho gọn.
			text = ""
		}
		if double && text != "" {
			out, double = append(out, text[0]), false
		}
		out = append(out, text...)
	}
	return string(out)
}
