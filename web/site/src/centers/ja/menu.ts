import { Brush, Copy, Headphones, House, Route, Type } from "lucide-react";
import type { CenterMenu } from "../languages";

const script = "Chữ viết";

export const menu: CenterMenu = {
  lang: "ja",
  sections: [
    { slug: "", label: "Trang chủ", icon: House, about: "" },
    { slug: "roadmap", label: "Lộ trình", icon: Route, about: "Bắt đầu từ chặng Kana, rồi lên N5 theo từng mục tiêu." },
    { slug: "writing", label: "Nhà chữ viết", icon: Brush, about: "Lối vào ba hệ chữ và phần ôn chữ mỗi ngày.", group: script },
    { slug: "hiragana", label: "Hiragana", icon: { glyph: "あ" }, about: "Bảng 46 chữ cơ bản, biến âm và âm ghép, có âm thanh, thứ tự nét và luyện viết.", group: script },
    { slug: "katakana", label: "Katakana", icon: { glyph: "ア" }, about: "Bảng 46 chữ dùng cho từ mượn, có âm thanh, thứ tự nét và luyện viết.", group: script },
    { slug: "kanji", label: "Kanji N5", icon: { glyph: "字" }, about: "Âm On, âm Kun, âm Hán Việt, bộ thủ và luyện viết từng nét.", group: script },
    { slug: "grammar", label: "Ngữ pháp", icon: Type, about: "Từng mẫu câu N5, có cách ghép và ví dụ kèm furigana." },
    { slug: "vocabulary", label: "Từ vựng", icon: Copy, about: "Từ N5 theo bài, có cách đọc, ví dụ và lịch ôn." },
    { slug: "skills", label: "Kỹ năng", icon: Headphones, about: "Luyện nghe, nói, đọc và viết câu." },
  ],
  tabs: [
    { slug: "", label: "Trang chủ", icon: House },
    { slug: "roadmap", label: "Lộ trình", icon: Route },
    { slug: "writing", label: "Chữ viết", icon: Brush },
  ],
};
