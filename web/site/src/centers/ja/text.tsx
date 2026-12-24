import { Fragment } from "react";
import { foreign, type Render } from "../../study/text";

const markup = /\{([^{}|]+)\|([^{}|]+)\}/;
const plain = foreign("ja");

/** Hiện {学生|がくせい} thành chữ có furigana. Công tắc furigana ẩn phần rt bằng CSS. */
export const japanese: Render = (text) =>
  text.split(markup).map((part, i, all) => {
    if (i % 3 === 0) return <Fragment key={i}>{plain(part)}</Fragment>;
    if (i % 3 === 2) return null;
    return <ruby key={i} lang="ja">{part}<rp>(</rp><rt>{all[i + 1]}</rt><rp>)</rp></ruby>;
  });
