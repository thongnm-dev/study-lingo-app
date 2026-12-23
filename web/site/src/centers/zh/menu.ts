import { AudioLines, Copy, Headphones, House, Route, Type, Volume2 } from "lucide-react";
import type { CenterMenu } from "../languages";

const sound = "Âm và Chữ";

export const menu: CenterMenu = {
  lang: "zh",
  sections: [
    { slug: "", label: "Trang chủ", icon: House, about: "" },
    { slug: "roadmap", label: "Lộ trình", icon: Route, about: "Lộ trình HSK 1 theo bài khóa. Mỗi bài có 5 bước: nghe, từ mới, mẫu câu, Hán tự, nói lại." },
    { slug: "sound-script", label: "Âm và Chữ", icon: Volume2, about: "Lối vào Pinyin, bốn thanh và Hán tự.", group: sound },
    { slug: "pinyin", label: "Pinyin", icon: { glyph: "ā" }, about: "Bảng thanh mẫu, vận mẫu và các âm tiết, nghe được đủ các thanh có thật.", group: sound },
    { slug: "tones", label: "4 thanh", icon: AudioLines, about: "Luyện tai phân biệt bốn thanh, ưu tiên cặp thanh bạn hay nhầm.", group: sound },
    { slug: "hanzi", label: "Hán tự", icon: { glyph: "字" }, about: "Pinyin, âm Hán Việt, thứ tự nét. Có nhãn riêng cho chữ chỉ cần đọc và chữ cần viết.", group: sound },
    { slug: "vocabulary", label: "Từ vựng", icon: Copy, about: "Từ HSK 1 theo bài khóa, có pinyin, ví dụ và lịch ôn." },
    { slug: "grammar", label: "Ngữ pháp", icon: Type, about: "Từng mẫu câu HSK 1, so sánh với tiếng Việt." },
    { slug: "skills", label: "Kỹ năng", icon: Headphones, about: "Luyện nghe, nói, đọc và viết câu." },
  ],
  tabs: [
    { slug: "", label: "Trang chủ", icon: House },
    { slug: "roadmap", label: "Lộ trình", icon: Route },
    { slug: "sound-script", label: "Âm & Chữ", icon: Volume2 },
  ],
};
