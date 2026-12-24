import { Examples, Fact, Mistakes } from "../../study/cards";
import { Listen } from "../../study/sound";
import { politeness, type JapaneseLesson } from "./study";
import { japanese } from "./text";

const scripts = { hiragana: "Hiragana", katakana: "Katakana" };

export function Kana({ k }: { k: JapaneseLesson["kana"][number] }) {
  return (
    <>
      <p className="stage-name">{scripts[k.script]}</p>
      <div className="word"><h1 lang="ja" className="big-glyph">{k.symbol}</h1><Listen src={k.audio} auto label={`Nghe ${k.romaji}`} /></div>
      <dl className="facts"><Fact name="Cách đọc">{k.romaji}</Fact></dl>
      {k.mnemonicVi && <p>{japanese(k.mnemonicVi)}</p>}
    </>
  );
}

export function Kanji({ k }: { k: JapaneseLesson["kanji"][number] }) {
  return (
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
  );
}

export function Word({ v }: { v: JapaneseLesson["vocab"][number] }) {
  return (
    <>
      <p className="stage-name">Từ vựng</p>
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
  );
}

export function Point({ g }: { g: JapaneseLesson["grammar"][number] }) {
  return (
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
  );
}
