import { Copy, House, LayoutGrid, Route, Type } from "lucide-react";
import type { CenterMenu } from "../languages";

export const menu: CenterMenu = {
  lang: "en",
  sections: [
    { slug: "", label: "Trang chủ", icon: House, about: "" },
    { slug: "roadmap", label: "Lộ trình", icon: Route, about: "Lộ trình A1 chia theo chương, mỗi chương là một tình huống thật như chào hỏi hay đi mua sắm." },
    { slug: "skills", label: "Kỹ năng", icon: LayoutGrid, about: "Luyện riêng nghe, nói, đọc, viết và xem kỹ năng nào đang chậm hơn." },
    { slug: "grammar", label: "Ngữ pháp", icon: Type, about: "Tra và học từng điểm ngữ pháp mà không cần đi theo lộ trình." },
    { slug: "vocabulary", label: "Từ vựng", icon: Copy, about: "Từ theo cấp và theo bài, có phiên âm, ví dụ và lịch ôn." },
  ],
  tabs: [
    { slug: "", label: "Trang chủ", icon: House },
    { slug: "roadmap", label: "Lộ trình", icon: Route },
    { slug: "skills", label: "Kỹ năng", icon: LayoutGrid },
  ],
};
