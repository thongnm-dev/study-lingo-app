import type { LucideIcon } from "lucide-react";

export type Lang = "en" | "ja" | "zh";

interface LanguageInfo { name: string; htmlLang: string; sample: string; mascot: string; mascotName: string; pitch: string }

/** Phần nhận diện của ba ngôn ngữ, dùng ở tầng tài khoản. Nội dung và menu của mỗi trung tâm nằm trong thư mục riêng. */
export const languages: Record<Lang, LanguageInfo> = {
  en: { name: "Tiếng Anh", htmlLang: "en", sample: "Aa", mascot: "/mascots/owl.svg", mascotName: "Cú", pitch: "Từ A1, cân bằng 4 kỹ năng" },
  ja: { name: "Tiếng Nhật", htmlLang: "ja", sample: "あ", mascot: "/mascots/cat.svg", mascotName: "Mèo", pitch: "Từ bảng chữ, hướng tới JLPT" },
  zh: { name: "Tiếng Trung", htmlLang: "zh-Hans", sample: "中", mascot: "/mascots/panda.svg", mascotName: "Gấu trúc", pitch: "Từ thanh điệu, hướng tới HSK" },
};
export const langs = Object.keys(languages) as Lang[];
export const isLang = (value: string): value is Lang => Object.hasOwn(languages, value);

/** Một mục trong menu của trung tâm. */
export interface Section {
  /** Phần đường dẫn sau mã ngôn ngữ. Rỗng là trang chủ. */
  slug: string;
  label: string;
  icon: LucideIcon | { glyph: string };
  /** Người học làm được gì ở mục này. */
  about: string;
  /** Tiêu đề nhóm trong thanh bên. */
  group?: string;
}

export interface CenterMenu {
  lang: Lang;
  /** Thanh bên trên Web, theo thứ tự. */
  sections: Section[];
  /** Ba mục đầu của thanh dưới trên điện thoại. Mục thứ ba là điểm riêng của mỗi ngôn ngữ. */
  tabs: { slug: string; label: string; icon: LucideIcon }[];
}
