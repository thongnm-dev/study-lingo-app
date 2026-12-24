"use client";
import { useParams } from "next/navigation";
import { call } from "../../account/api";
import { Study } from "../../study/load";
import { Player, type Card } from "../../study/player";
import { Furigana } from "./furigana";
import { Kana, Kanji, Point, Word } from "./items";
import { practiceHref, writable } from "./script";
import { lessonHref, type JapaneseLesson, type JapaneseRoadmap } from "./study";
import { japanese } from "./text";

const cards = (lesson: JapaneseLesson): Card[] => [
  ...lesson.kana.map((k) => ({ id: k.id, view: <Kana k={k} /> })),
  ...lesson.kanji.map((k) => ({ id: k.id, view: <Kanji k={k} /> })),
  ...lesson.vocab.map((v) => ({ id: v.id, view: <Word v={v} /> })),
  ...lesson.grammar.map((g) => ({ id: g.id, view: <Point g={g} /> })),
];

const finish = async () => {
  const { next } = await call<JapaneseRoadmap>("GET", "/ja/roadmap");
  return next && { href: lessonHref(next.id), label: `Học tiếp: ${next.titleVi}` };
};

/** Bài chữ viết: học xong thì mời viết các chữ vừa học. Âm ghép không viết riêng. */
const writing = ({ kana, kanji }: JapaneseLesson) => {
  const symbols = kanji.length > 0 ? kanji.map((k) => k.symbol) : kana.map((k) => k.symbol).filter(writable);
  return symbols.length > 0 ? { href: practiceHref(kanji.length > 0 ? "kanji" : kana[0]!.script, symbols), label: `Luyện viết ${symbols.length} chữ vừa học` } : undefined;
};

/** JA-04. Học một bài. */
export function LessonPage() {
  const { id } = useParams<{ id: string }>();
  return (
    <Study<JapaneseLesson> lang="ja" path={`/units/${id}`} key={id}>
      {(lesson) => <Furigana>{(toggle) => <Player lang="ja" lesson={lesson} cards={cards(lesson)} render={japanese} back="/ja/roadmap" finish={finish} more={writing(lesson)} tools={toggle} />}</Furigana>}
    </Study>
  );
}
