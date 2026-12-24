import type { ReactNode } from "react";
import { Listen } from "./sound";
import type { Render } from "./text";
import type { Example, Mistake } from "./types";

export function Examples({ list, render }: { list: Example[]; render: Render }) {
  return (
    <ul className="examples">
      {list.map((e) => (
        <li key={e.text}>
          <div><p className="sentence">{render(e.text)}</p>{e.pinyin && <p lang="zh-Latn-pinyin">{e.pinyin}</p>}<p className="muted">{e.vi}</p></div>
          <Listen src={e.audio} label="Nghe câu ví dụ" />
        </li>
      ))}
    </ul>
  );
}

export function Mistakes({ list, render }: { list: Mistake[]; render: Render }) {
  if (list.length === 0) return null;
  return (
    <>
      <h2>Lỗi hay gặp</h2>
      <ul className="mistakes">
        {list.map((m) => (
          <li key={m.wrong}>
            <p><span className="sr-only">Sai: </span><del>{render(m.wrong)}</del></p>
            <p><span className="sr-only">Đúng: </span><ins>{render(m.right)}</ins></p>
            <p className="muted">{render(m.whyVi)}</p>
          </li>
        ))}
      </ul>
    </>
  );
}

/** Một dòng thông tin ngắn, ví dụ âm Hán Việt hoặc cách đọc. */
export function Fact({ name, children }: { name: string; children: ReactNode }) {
  return <div className="fact"><dt>{name}</dt><dd>{children}</dd></div>;
}
