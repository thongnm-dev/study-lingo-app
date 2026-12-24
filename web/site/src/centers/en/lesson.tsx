"use client";
import { useParams } from "next/navigation";
import { call } from "../../account/api";
import { Examples, Fact, Mistakes } from "../../study/cards";
import { Study } from "../../study/load";
import { Player, type Card } from "../../study/player";
import { Listen } from "../../study/sound";
import { english } from "../../study/text";
import { lessonHref, type EnglishLesson, type EnglishRoadmap } from "./study";

const cards = (lesson: EnglishLesson): Card[] => [
  ...lesson.vocab.map((v) => ({
    id: v.id,
    view: (
      <>
        <p className="stage-name">Từ mới</p>
        <div className="word"><h1 lang="en">{v.headword}</h1><Listen src={v.audio} auto label={`Nghe từ ${v.headword}`} /></div>
        <dl className="facts"><Fact name="Mỹ">{v.ipaUs}</Fact>{v.ipaUk && v.ipaUk !== v.ipaUs && <Fact name="Anh">{v.ipaUk}</Fact>}<Fact name="Loại từ">{v.pos}</Fact></dl>
        <p className="meaning">{v.vi}</p>
        <Examples list={v.examples} render={english} />
      </>
    ),
  })),
  ...lesson.grammar.map((g) => ({
    id: g.id,
    view: (
      <>
        <p className="stage-name">Ngữ pháp</p>
        <h1>{g.titleVi}</h1>
        <p>{g.usageVi}</p>
        <ul className="formula">{g.formula.map((f) => <li key={f}>{f}</li>)}</ul>
        <p>{g.explanationVi}</p>
        <Examples list={g.examples} render={english} />
        <Mistakes list={g.mistakes} render={english} />
      </>
    ),
  })),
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
