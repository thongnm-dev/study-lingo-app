"use client";
import { useParams } from "next/navigation";
import { call } from "../../account/api";
import { Study } from "../../study/load";
import { Player, type Card } from "../../study/player";
import { Furigana } from "./furigana";
import { Kana, Kanji, Point, Word } from "./items";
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

/** JA-04. Học một bài. */
export function LessonPage() {
  const { id } = useParams<{ id: string }>();
  return (
    <Study<JapaneseLesson> lang="ja" path={`/units/${id}`} key={id}>
      {(lesson) => <Furigana>{(toggle) => <Player lang="ja" lesson={lesson} cards={cards(lesson)} render={japanese} back="/ja/roadmap" finish={finish} tools={toggle} />}</Furigana>}
    </Study>
  );
}
