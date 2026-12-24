import { Examples, Fact, Mistakes } from "../../study/cards";
import { Listen } from "../../study/sound";
import { english } from "../../study/text";
import type { EnglishLesson } from "./study";

export function Word({ v }: { v: EnglishLesson["vocab"][number] }) {
  return (
    <>
      <p className="stage-name">Từ vựng</p>
      <div className="word"><h1 lang="en">{v.headword}</h1><Listen src={v.audio} auto label={`Nghe từ ${v.headword}`} /></div>
      <dl className="facts"><Fact name="Mỹ">{v.ipaUs}</Fact>{v.ipaUk && v.ipaUk !== v.ipaUs && <Fact name="Anh">{v.ipaUk}</Fact>}<Fact name="Loại từ">{v.pos}</Fact></dl>
      <p className="meaning">{v.vi}</p>
      <Examples list={v.examples} render={english} />
    </>
  );
}

export function Point({ g }: { g: EnglishLesson["grammar"][number] }) {
  return (
    <>
      <p className="stage-name">Ngữ pháp</p>
      <h1>{g.titleVi}</h1>
      <p>{g.usageVi}</p>
      <ul className="formula">{g.formula.map((f) => <li key={f}>{f}</li>)}</ul>
      <p>{g.explanationVi}</p>
      <Examples list={g.examples} render={english} />
      <Mistakes list={g.mistakes} render={english} />
    </>
  );
}
