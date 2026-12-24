"use client";
import { Entry, Library } from "../../study/library";
import { PracticePage } from "../../study/practice";
import { ReviewPage } from "../../study/review";
import { Listen } from "../../study/sound";
import { Characters, Related } from "../../study/word-parts";
import { Point, Word } from "./items";
import { stepHref, type ChineseDue, type ChinesePoint, type ChineseWord, type ChineseWordDetail } from "./study";
import { chinese } from "./text";

const text = ({ lesson }: ChineseWord | ChinesePoint) => ({ id: lesson.textUnitId, title: lesson.textUnitTitleVi });
const lesson = ({ lesson: l }: ChineseWord | ChinesePoint) => ({ href: stepHref(l.textUnitId, l.id), title: `${l.textUnitTitleVi} ${l.titleVi}` });

/** ZH-17. Từ vựng theo bài khóa. */
export const Vocabulary = () => (
  <Library<ChineseWord> lang="zh" kind="vocabulary" reading="Pinyin" group={text}
    row={(v) => ({ text: <span lang="zh-Hans">{v.simplified}</span>, reading: <span lang="zh-Latn-pinyin">{v.pinyin}</span>, vi: v.vi })} />
);

/** ZH-18. */
export const WordPage = () => (
  <Entry<ChineseWordDetail> lang="zh" kind="vocabulary" name={(v) => v.simplified} lesson={lesson}
    view={(v) => (
      <>
        <Word v={v} />
        <Characters title="Chữ trong từ" list={v.characters.map((h) => ({ id: h.id, glyph: <span lang="zh-Hans">{h.simplified}</span>, about: `${h.pinyin}, ${h.hanViet}: ${h.vi}` }))} />
        <Related lang="zh" list={v.related.map((r) => ({ id: r.id, text: <span lang="zh-Hans">{r.simplified}</span>, vi: r.vi }))} />
      </>
    )} />
);

/** ZH-15. Mẫu câu theo bài khóa. */
export const Grammar = () => <Library<ChinesePoint> lang="zh" kind="grammar" group={text} row={(g) => ({ text: <span lang="zh-Hans">{g.pattern}</span>, vi: chinese(g.explanationVi) })} />;

/** ZH-16. */
export const PointPage = () => <Entry<ChinesePoint> lang="zh" kind="grammar" name={(g) => g.pattern} view={(g) => <Point g={g} />} lesson={lesson} />;

export const Practice = () => <PracticePage lang="zh" render={chinese} />;

/** ZH-19. Có bản thu thì hỏi bằng tai trước. Chưa có thì hỏi bằng chữ. */
export const Review = () => (
  <ReviewPage<ChineseDue> lang="zh" faces={({ vocab: v, grammar: g }) => {
    if (!v) return { front: <h1 lang="zh-Hans">{g!.pattern}</h1>, ask: "Dùng khi nào? Thứ tự từ ra sao?", back: <Point g={g!} /> };
    const pinyin = { label: "Gợi ý: hiện pinyin", view: <p className="sentence" lang="zh-Latn-pinyin">{v.pinyin}</p> };
    const glyph = <h1 lang="zh-Hans">{v.simplified}</h1>;
    return v.audio
      ? { front: <Listen big auto src={v.audio} label="Nghe từ này" />, ask: "Từ này nghĩa là gì, mang thanh nào?", hints: [pinyin, { label: "Gợi ý: hiện chữ", view: glyph }], back: <Word v={v} /> }
      : { front: glyph, ask: "Đọc thế nào? Nghĩa là gì?", hints: [pinyin], back: <Word v={v} /> };
  }} />
);
