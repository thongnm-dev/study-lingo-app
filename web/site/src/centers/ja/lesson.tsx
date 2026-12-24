"use client";
import { useParams } from "next/navigation";
import { useEffect, useState } from "react";
import { call } from "../../account/api";
import { Examples, Fact, Mistakes } from "../../study/cards";
import { Study } from "../../study/load";
import { Player, type Card } from "../../study/player";
import { Listen } from "../../study/sound";
import { lessonHref, politeness, type JapaneseLesson, type JapaneseRoadmap } from "./study";
import { japanese } from "./text";

const scripts = { hiragana: "Hiragana", katakana: "Katakana" };

const cards = (lesson: JapaneseLesson): Card[] => [
  ...lesson.kana.map((k) => ({
    id: k.id,
    view: (
      <>
        <p className="stage-name">{scripts[k.script]}</p>
        <div className="word"><h1 lang="ja" className="big-glyph">{k.symbol}</h1><Listen src={k.audio} auto label={`Nghe ${k.romaji}`} /></div>
        <dl className="facts"><Fact name="Cách đọc">{k.romaji}</Fact></dl>
        {k.mnemonicVi && <p>{japanese(k.mnemonicVi)}</p>}
      </>
    ),
  })),
  ...lesson.kanji.map((k) => ({
    id: k.id,
    view: (
      <>
        <p className="stage-name">Kanji</p>
        <h1 lang="ja" className="big-glyph">{k.symbol}</h1>
        <p className="meaning">{k.vi}</p>
        <dl className="facts">
          <Fact name="Hán Việt">{k.hanViet}</Fact>
          {k.on.length > 0 && <Fact name="Âm On"><span lang="ja">{k.on.join("、")}</span></Fact>}
          {k.kun.length > 0 && <Fact name="Âm Kun"><span lang="ja">{k.kun.join("、")}</span></Fact>}
          <Fact name="Bộ thủ"><span lang="ja">{k.radical}</span></Fact><Fact name="Số nét">{k.strokeCount}</Fact>
        </dl>
      </>
    ),
  })),
  ...lesson.vocab.map((v) => ({
    id: v.id,
    view: (
      <>
        <p className="stage-name">Từ mới</p>
        <div className="word"><h1 lang="ja">{v.written}</h1><Listen src={v.audio} auto label="Nghe từ này" /></div>
        <dl className="facts">
          {v.kana !== v.written && <Fact name="Cách đọc"><span lang="ja">{v.kana}</span></Fact>}
          {v.hanViet && <Fact name="Hán Việt">{japanese(v.hanViet)}</Fact>}
          <Fact name="Loại từ">{v.pos}</Fact>
          {v.pitchAccent !== null && <Fact name="Trọng âm">{v.pitchAccent}</Fact>}
        </dl>
        <p className="meaning">{v.vi}</p>
        <Examples list={v.examples} render={japanese} />
      </>
    ),
  })),
  ...lesson.grammar.map((g) => ({
    id: g.id,
    view: (
      <>
        <p className="stage-name">Mẫu câu</p>
        <h1 lang="ja">{g.pattern}</h1>
        <p className="meaning">{g.vi}</p>
        <ul className="formula">{g.connection.map((c) => <li key={c}>{japanese(c)}</li>)}</ul>
        <dl className="facts"><Fact name="Sắc thái">{politeness[g.politeness]}</Fact></dl>
        <p>{japanese(g.explanationVi)}</p>
        <Examples list={g.examples} render={japanese} />
        <Mistakes list={g.mistakes} render={japanese} />
      </>
    ),
  })),
];

const finish = async () => {
  const { next } = await call<JapaneseRoadmap>("GET", "/ja/roadmap");
  return next && { href: lessonHref(next.id), label: `Học tiếp: ${next.titleVi}` };
};

const key = "langloop.furigana";

/** JA-04. Học một bài. Công tắc furigana áp dụng ngay cho mọi câu và nhớ trên máy này. */
export function LessonPage() {
  const { id } = useParams<{ id: string }>();
  const [furigana, setFurigana] = useState(true);
  useEffect(() => { try { setFurigana(localStorage.getItem(key) !== "off"); } catch { /* trình duyệt chặn lưu trữ: dùng mặc định */ } }, []);
  const toggle = (on: boolean) => {
    setFurigana(on);
    try { localStorage.setItem(key, on ? "on" : "off"); } catch { /* chỉ áp dụng cho lần này */ }
  };
  return (
    <Study<JapaneseLesson> lang="ja" path={`/units/${id}`} key={id}>
      {(lesson) => (
        <div data-furigana={furigana ? "on" : "off"}>
          <Player lang="ja" lesson={lesson} cards={cards(lesson)} render={japanese} back="/ja/roadmap" finish={finish}
            tools={<label className="tool"><input type="checkbox" role="switch" className="switch" checked={furigana} onChange={(e) => toggle(e.target.checked)} />Furigana</label>} />
        </div>
      )}
    </Study>
  );
}
