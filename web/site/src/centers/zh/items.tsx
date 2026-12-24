import { Examples, Fact, Mistakes } from "../../study/cards";
import { Listen } from "../../study/sound";
import type { ChineseStep } from "./study";
import { chinese } from "./text";

export function Word({ v }: { v: ChineseStep["vocab"][number] }) {
  return (
    <>
      <p className="stage-name">Từ vựng</p>
      <div className="word"><h1 lang="zh-Hans">{v.simplified}</h1><Listen src={v.audio} auto label="Nghe từ này" /></div>
      <dl className="facts"><Fact name="Pinyin"><span lang="zh-Latn-pinyin">{v.pinyin}</span></Fact><Fact name="Hán Việt">{v.hanViet}</Fact><Fact name="Loại từ">{v.pos}</Fact></dl>
      <p className="meaning">{v.vi}</p>
      <Examples list={v.examples} render={chinese} />
    </>
  );
}

export function Point({ g }: { g: ChineseStep["grammar"][number] }) {
  return (
    <>
      <p className="stage-name">Mẫu câu</p>
      <h1 lang="zh-Hans">{g.pattern}</h1>
      <ol className="word-order" aria-label="Thứ tự từ">{g.wordOrder.map((w) => <li key={w}>{chinese(w)}</li>)}</ol>
      {g.contrastVi && <p className="hint">{chinese(g.contrastVi)}</p>}
      <p>{chinese(g.explanationVi)}</p>
      <Examples list={g.examples} render={chinese} />
      <Mistakes list={g.mistakes} render={chinese} />
    </>
  );
}

export function Hanzi({ h }: { h: ChineseStep["hanzi"][number] }) {
  return (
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
  );
}
