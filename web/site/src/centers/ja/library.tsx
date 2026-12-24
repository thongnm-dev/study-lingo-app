"use client";
import { Entry, Library } from "../../study/library";
import { PracticePage } from "../../study/practice";
import { ReviewPage } from "../../study/review";
import { Listen } from "../../study/sound";
import { Characters, Related } from "../../study/word-parts";
import { Furigana } from "./furigana";
import { Point, Word } from "./items";
import { lessonHref, type JapaneseDue, type JapanesePoint, type JapaneseWord, type JapaneseWordDetail } from "./study";
import { japanese } from "./text";

const lesson = ({ lesson: l }: JapaneseWord | JapanesePoint) => ({ href: lessonHref(l.id), title: l.titleVi });
const stage = ({ lesson }: JapanesePoint) => ({ id: lesson.stageTitleVi, title: lesson.stageTitleVi });

/** JA-19. Từ vựng theo bài. */
export const Vocabulary = () => (
  <Library<JapaneseWord> lang="ja" kind="vocabulary" reading="Cách đọc" group={({ lesson }) => ({ id: lesson.id, title: lesson.titleVi })}
    row={(v) => ({ text: <span lang="ja">{v.written}</span>, reading: v.kana !== v.written && <span lang="ja">{v.kana}</span>, vi: v.vi })} />
);

/** JA-20. */
export const WordPage = () => (
  <Furigana>{(toggle) => (
    <Entry<JapaneseWordDetail> lang="ja" kind="vocabulary" name={(v) => v.written} lesson={lesson} tools={toggle}
      view={(v) => (
        <>
          <Word v={v} />
          <Characters title="Kanji trong từ" list={v.characters.map((k) => ({ id: k.id, glyph: <span lang="ja">{k.symbol}</span>, about: `${k.hanViet}: ${k.vi}` }))} />
          <Related lang="ja" list={v.related.map((r) => ({ id: r.id, text: <span lang="ja">{r.written}</span>, vi: r.vi }))} />
        </>
      )} />
  )}</Furigana>
);

/** JA-17. Mẫu câu theo chặng. */
export const Grammar = () => <Library<JapanesePoint> lang="ja" kind="grammar" group={stage} row={(g) => ({ text: <span lang="ja">{g.pattern}</span>, vi: g.vi })} />;

/** JA-18. */
export const PointPage = () => (
  <Furigana>{(toggle) => <Entry<JapanesePoint> lang="ja" kind="grammar" name={(g) => g.pattern} view={(g) => <Point g={g} />} lesson={lesson} tools={toggle} />}</Furigana>
);

export const Practice = () => <Furigana>{() => <PracticePage lang="ja" render={japanese} />}</Furigana>;

/** JA-21. Mặt trước không có furigana, mở gợi ý mới thấy cách đọc. */
export const Review = () => (
  <Furigana>{() => <ReviewPage<JapaneseDue> lang="ja" faces={({ vocab: v, grammar: g }) => (v
    ? {
        front: <h1 lang="ja">{v.written}</h1>, ask: v.kana === v.written ? "Nghĩa là gì?" : "Đọc thế nào? Nghĩa là gì?",
        hints: v.kana === v.written ? [] : [{ label: "Gợi ý: hiện cách đọc", view: <p className="sentence"><span lang="ja">{v.kana}</span> <Listen src={v.audio} label="Nghe từ này" /></p> }],
        back: <Word v={v} />,
      }
    : { front: <h1 lang="ja">{g!.pattern}</h1>, ask: "Nghĩa là gì? Ghép thế nào?", back: <Point g={g!} /> })} />}</Furigana>
);
