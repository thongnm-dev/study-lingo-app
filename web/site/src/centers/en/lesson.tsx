"use client";
import { useParams } from "next/navigation";
import { call } from "../../account/api";
import { Study } from "../../study/load";
import { Player, type Card } from "../../study/player";
import { english } from "../../study/text";
import { Point, Word } from "./items";
import { lessonHref, type EnglishLesson, type EnglishRoadmap } from "./study";

const cards = (lesson: EnglishLesson): Card[] => [
  ...lesson.vocab.map((v) => ({ id: v.id, view: <Word v={v} /> })),
  ...lesson.grammar.map((g) => ({ id: g.id, view: <Point g={g} /> })),
];

const finish = async () => {
  const { next } = await call<EnglishRoadmap>("GET", "/en/roadmap");
  return next && { href: lessonHref(next.id), label: `Học tiếp: ${next.titleVi}` };
};

/** EN-04. Học một bài. */
export function LessonPage() {
  const { id } = useParams<{ id: string }>();
  return (
    <Study<EnglishLesson> lang="en" path={`/units/${id}`} key={id}>
      {(lesson) => <Player lang="en" lesson={lesson} cards={cards(lesson)} render={english} back="/en/roadmap" finish={finish} />}
    </Study>
  );
}
