import Image from "next/image";
import type { ReactNode } from "react";
import { languages, langs, type Lang } from "../centers/languages";

export function Mascot({ lang, size, className }: { lang: Lang; size: number; className?: string }) {
  return <Image src={languages[lang].mascot} alt="" width={size} height={size} className={className} unoptimized />;
}

export function Trio({ size }: { size: number }) {
  return <div className="trio" aria-hidden>{langs.map((lang) => <Mascot key={lang} lang={lang} size={size} />)}</div>;
}

export function ErrorCard({ message, onRetry }: { message: string; onRetry: () => void }) {
  return (
    <div className="card empty" role="alert">
      <h2>Chưa tải được</h2>
      <p>{message}</p>
      <button type="button" className="button secondary" onClick={onRetry}>Thử lại</button>
    </div>
  );
}

/** Trạng thái trống: linh vật, một câu giải thích, một hành động. */
export function Empty({ lang, title, children, action }: { lang?: Lang; title: string; children: ReactNode; action?: ReactNode }) {
  return (
    <div className="card empty">
      {lang ? <Mascot lang={lang} size={120} /> : <Trio size={88} />}
      <h2>{title}</h2>
      <p className="muted">{children}</p>
      {action}
    </div>
  );
}
