"use client";
import { useParams } from "next/navigation";
import { call } from "../../account/api";
import { Examples, Fact, Mistakes } from "../../study/cards";
import { Study } from "../../study/load";
import { Player, type Card } from "../../study/player";
import { Listen } from "../../study/sound";
import { foreign } from "../../study/text";
import { Dialogue } from "./dialogue";
import { stepHref, unitHref, type ChineseRoadmap, type ChineseStep } from "./study";

const chinese = foreign("zh-Hans");

const cards = (step: ChineseStep): Card[] => [
  ...(step.type === "listen" || step.type === "retell" ? [{ id: "dialogue", view: <><p className="stage-name">Hội thoại</p><h1>{step.textUnitTitleVi}</h1><Dialogue lines={step.dialogue} /></> }] : []),
  ...step.vocab.map((v) => ({
    id: v.id,
    view: (
      <>
        <p className="stage-name">Từ mới</p>
        <div className="word"><h1 lang="zh-Hans">{v.simplified}</h1><Listen src={v.audio} auto label="Nghe từ này" /></div>
        <dl className="facts"><Fact name="Pinyin"><span lang="zh-Latn-pinyin">{v.pinyin}</span></Fact><Fact name="Hán Việt">{v.hanViet}</Fact><Fact name="Loại từ">{v.pos}</Fact></dl>
        <p className="meaning">{v.vi}</p>
        <Examples list={v.examples} render={chinese} />
      </>
    ),
  })),
  ...step.grammar.map((g) => ({
    id: g.id,
    view: (
      <>
        <p className="stage-name">Mẫu câu</p>
        <h1 lang="zh-Hans">{g.pattern}</h1>
        <ol className="word-order" aria-label="Thứ tự từ">{g.wordOrder.map((w) => <li key={w}>{chinese(w)}</li>)}</ol>
        {g.contrastVi && <p className="hint">{chinese(g.contrastVi)}</p>}
        <p>{chinese(g.explanationVi)}</p>
        <Examples list={g.examples} render={chinese} />
        <Mistakes list={g.mistakes} render={chinese} />
      </>
    ),
  })),
  ...step.hanzi.map((h) => ({
    id: h.id,
    view: (
      <>
        <p className="stage-name">Hán tự {h.writable ? <span className="tag">Cần viết</span> : <span className="tag">Chỉ cần đọc</span>}</p>
        <h1 lang="zh-Hans" className="big-glyph">{h.simplified}</h1>
        <p className="meaning">{chinese(h.vi)}</p>
        <dl className="facts">
          <Fact name="Pinyin"><span lang="zh-Latn-pinyin">{h.pinyin}</span></Fact><Fact name="Hán Việt">{h.hanViet}</Fact>
          <Fact name="Bộ thủ"><span lang="zh-Hans">{h.radical}</span></Fact><Fact name="Số nét">{h.strokeCount}</Fact>
        </dl>
        {h.mnemonicVi && <p>{chinese(h.mnemonicVi)}</p>}
      </>
    ),
  })),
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
