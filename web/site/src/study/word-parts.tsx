import Link from "next/link";
import type { ReactNode } from "react";
import type { Lang } from "../centers/languages";

/** Các chữ tạo nên từ. Chưa có dữ liệu thì ẩn. */
export function Characters({ title, list }: { title: string; list: { id: string; glyph: ReactNode; about: string }[] }) {
  if (list.length === 0) return null;
  return <><h2>{title}</h2><ul className="characters">{list.map((c) => <li key={c.id}><b className="glyph">{c.glyph}</b><span>{c.about}</span></li>)}</ul></>;
}

/** Các từ cùng cấp có chung chữ Hán. */
export function Related({ lang, list }: { lang: Lang; list: { id: string; text: ReactNode; vi: string }[] }) {
  if (list.length === 0) return null;
  return <><h2>Từ liên quan</h2><ul className="rows">{list.map((w) => <li key={w.id}><Link className="row" href={`/${lang}/vocabulary/${w.id}`}><b>{w.text}</b><span className="muted">{w.vi}</span></Link></li>)}</ul></>;
}
