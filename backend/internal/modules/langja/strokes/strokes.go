// Package strokes giữ dữ liệu nét của chữ Nhật để thiết bị phát từng nét và chấm chữ viết. Nguồn và giấy phép ở NOTICE.md.
package strokes

import (
	_ "embed"
	"encoding/json"
	"fmt"
)

//go:embed strokes.json
var raw []byte

// Data là dữ liệu nét. Mỗi chữ là các nét theo đúng thứ tự viết, giữ nguyên JSON vì máy chủ không chấm chữ.
type Data struct {
	Version string `json:"version"`
	Source  string `json:"source"`
	License string `json:"license"`
	// Rivals là các chữ dễ nhầm với một chữ.
	Rivals map[string][]string        `json:"rivals"`
	Chars  map[string]json.RawMessage `json:"chars"`
}

// Load đọc dữ liệu đi kèm chương trình.
func Load() (Data, error) {
	var d Data
	if err := json.Unmarshal(raw, &d); err != nil {
		return d, fmt.Errorf("decode strokes: %w", err)
	}
	return d, nil
}

// Pick trả các chữ được hỏi kèm mẫu của chữ dễ nhầm, bỏ qua chữ chưa có dữ liệu.
func (d Data) Pick(symbols []string) Data {
	out := Data{Version: d.Version, Source: d.Source, License: d.License, Rivals: map[string][]string{}, Chars: map[string]json.RawMessage{}}
	for _, s := range symbols {
		strokes, ok := d.Chars[s]
		if !ok {
			continue
		}
		out.Chars[s], out.Rivals[s] = strokes, append([]string{}, d.Rivals[s]...)
		for _, r := range d.Rivals[s] {
			out.Chars[r] = d.Chars[r]
		}
	}
	return out
}
