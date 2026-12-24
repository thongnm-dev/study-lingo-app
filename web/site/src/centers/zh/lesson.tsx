"use client";
import { useParams } from "next/navigation";
import { call } from "../../account/api";
import { Study } from "../../study/load";
import { Player, type Card } from "../../study/player";
import { Dialogue } from "./dialogue";
import { Hanzi, Point, Word } from "./items";
import { stepHref, unitHref, type ChineseRoadmap, type ChineseStep } from "./study";
import { chinese } from "./text";

const cards = (step: ChineseStep): Card[] => [
  ...(step.type === "listen" || step.type === "retell" ? [{ id: "dialogue", view: <><p className="stage-name">Hội thoại</p><h1>{step.textUnitTitleVi}</h1><Dialogue lines={step.dialogue} /></> }] : []),
  ...step.vocab.map((v) => ({ id: v.id, view: <Word v={v} /> })),
  ...step.grammar.map((g) => ({ id: g.id, view: <Point g={g} /> })),
  ...step.hanzi.map((h) => ({ id: h.id, view: <Hanzi h={h} /> })),
];

const finish = async () => {
  const { next } = await call<ChineseRoadmap>("GET", "/zh/roadmap");
  return next && { href: stepHref(next.textUnitId, next.id), label: next.number === 1 ? `Bài kế: ${next.textUnitTitleVi}` : `Bước ${next.number}: ${next.titleVi}` };
};

/** ZH-04. Học một bước của bài khóa. */
export function StepPage() {
  const { id, step } = useParams<{ id: string; step: string }>();
  return (
    <Study<ChineseStep> lang="zh" path={`/units/${step}`} key={step}>
      {(lesson) => <Player lang="zh" lesson={lesson} cards={cards(lesson)} render={chinese} back={unitHref(id)} finish={finish} />}
    </Study>
  );
}
