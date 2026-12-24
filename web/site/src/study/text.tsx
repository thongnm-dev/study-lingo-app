import { Fragment, type ReactNode } from "react";

/** Cách hiện chữ của một ngôn ngữ. Câu hỏi trộn tiếng Việt với chữ nước ngoài, nên mỗi ngôn ngữ tự đánh dấu phần chữ của mình. */
export type Render = (text: string) => ReactNode;

export const english: Render = (text) => text;

const han = /([\p{Script=Han}\p{Script=Hiragana}\p{Script=Katakana}ー々〜、。！？「」…]+)/u;
/** Bọc các đoạn chữ Hán và Kana trong thẻ lang, để dùng đúng phông và trình đọc màn hình đọc đúng tiếng. */
export const foreign = (lang: "ja" | "zh-Hans"): Render => (text) =>
  text.split(han).map((part, i) => (i % 2 ? <span key={i} lang={lang}>{part}</span> : <Fragment key={i}>{part}</Fragment>));
