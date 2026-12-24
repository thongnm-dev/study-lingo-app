package domain

import (
	"strings"
	"unicode"

	"golang.org/x/text/unicode/norm"
)

// SearchKey gộp các cách gọi của một mục thành chuỗi chữ thường, không dấu.
// Thiết bị bỏ dấu câu tìm theo cùng luật rồi so khớp một phần, nên "hoc sinh" tìm được "học sinh" và "xue" tìm được "xué".
func SearchKey(parts ...string) string {
	kept := parts[:0:0]
	for _, p := range parts {
		plain := strings.Map(func(r rune) rune {
			switch {
			case unicode.Is(unicode.Mn, r):
				return -1
			case r == 'đ':
				return 'd'
			}
			return r
		}, norm.NFD.String(strings.ToLower(p)))
		if plain != "" {
			kept = append(kept, plain)
		}
	}
	return strings.Join(kept, " | ")
}

// ShareHan cho biết hai từ có chung một chữ Hán.
func ShareHan(a, b string) bool {
	return strings.ContainsFunc(a, func(r rune) bool { return unicode.Is(unicode.Han, r) && strings.ContainsRune(b, r) })
}
