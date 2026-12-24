"use client";
import { ChevronLeft, ChevronRight, PenLine } from "lucide-react";
import Link from "next/link";
import { notFound, useParams } from "next/navigation";
import { useState } from "react";
import { Study } from "../../study/load";
import { describe } from "../../study/schedule";
import { Listen } from "../../study/sound";
import { charHref, columns, learned, nextRow, practiceHref, rows, sameSound, scriptNames, writable } from "./script";
import { Glyph, StrokeSource, useTemplates } from "./strokes";
import type { Character, KanaEntry, Script } from "./study";

const groups = [
  { id: "basic", label: "46 chữ cơ bản" }, { id: "voiced", label: "Biến âm" }, { id: "combo", label: "Âm ghép" }, { id: "loanword", label: "Âm từ mượn" },
] as const;
type Group = (typeof groups)[number]["id"];
/** Cột của bảng âm ghép là ba chữ nhỏ ゃ, ゅ, ょ. */
const columnsOf = (group: Group) => (group === "combo" ? (["a", "u", "o"] as const) : columns);

/** JA-06, JA-09. Bảng chữ: chạm một ô để xem nhanh. */
export function KanaChart({ script }: { script: Script }) {
  return <Study<{ items: KanaEntry[] }> lang="ja" path="/kana">{({ items }) => <Chart script={script} all={items} />}</Study>;
}

function Chart({ script, all }: { script: Script; all: KanaEntry[] }) {
  const [group, setGroup] = useState<Group>("basic");
  const [pairs, setPairs] = useState(false);
  const [picked, setPicked] = useState<KanaEntry | null>(null);
  const mine = all.filter((k) => k.script === script), shown = mine.filter((k) => k.group === group), basic = mine.filter((k) => k.group === "basic");
  const fresh = learned(mine) === 0, next = nextRow(shown), name = scriptNames[script];
  return (
    <>
      <title>{`Bảng ${name} | LangLoop`}</title>
      <div className="chart-head">
        <div><h1>{name}</h1><p className="muted">Đã học {learned(basic)}/{basic.length} chữ cơ bản</p></div>
        <div className="home-links"><Link className="more" href="/ja/writing/review">Ôn chữ</Link></div>
      </div>
      <div className="filters" role="group" aria-label="Phần của bảng">
        {groups.filter((g) => g.id !== "loanword" || script === "katakana").map((g) => (
          <button key={g.id} type="button" className="toggle" aria-pressed={group === g.id} onClick={() => { setGroup(g.id); setPicked(null); }}>{g.label}</button>
        ))}
        {script === "katakana" && group !== "loanword" && <button type="button" className="toggle" aria-pressed={pairs} onClick={() => setPairs(!pairs)}>Kèm Hiragana cùng âm</button>}
      </div>
      {group === "loanword" && <p className="muted">Các âm này chỉ dùng để viết từ mượn. Dấu ー kéo dài nguyên âm đứng trước.</p>}
      {group === "combo" && <p className="muted">Âm ghép là một chữ cột i đi với ゃ, ゅ hoặc ょ viết nhỏ, đọc liền một nhịp.</p>}
      <div className="chart-layout">
        <div className="card chart-card">
          <table className="chart" data-columns={columnsOf(group).length}>
            <caption className="sr-only">Bảng {name}, {groups.find((g) => g.id === group)!.label}</caption>
            <thead><tr>{columnsOf(group).map((c) => <th key={c} scope="col">{group === "combo" ? `y${c}` : c}</th>)}</tr></thead>
            <tbody>
              {rows(shown).map((row, i) => (
                <tr key={row.key} data-start={(fresh && group === "basic" && i === 0) || undefined}>
                  {columnsOf(group).map((c) => {
                    const k = row.cells.find((o) => o.column === c);
                    const twin = k && pairs && sameSound(k, all);
                    return (
                      <td key={c}>{k && (
                        <button type="button" className="kana-cell" aria-pressed={picked?.id === k.id} data-strength={k.cards.read ? k.cards.read.strength : undefined} onClick={() => setPicked(picked?.id === k.id ? null : k)}>
                          <span lang="ja">{k.symbol}</span>{twin && <span lang="ja" className="twin">{twin.symbol}</span>}<small>{k.romaji}</small><span className="sr-only">{describe(k.cards.read)}</span>
                        </button>
                      )}</td>
                    );
                  })}
                </tr>
              ))}
            </tbody>
          </table>
          {fresh && group === "basic" && <p className="start-here">Bắt đầu ở hàng đầu tiên: {mine.slice(0, 5).map((k) => k.romaji).join(", ")}.</p>}
          {next && <Link className="button wide-button" href={practiceHref(script, next.cells.map((k) => k.symbol))}><PenLine size={20} aria-hidden />Luyện viết hàng {next.cells[0]!.romaji}</Link>}
        </div>
        {picked && <Quick k={picked} twin={script === "katakana" ? sameSound(picked, all) : undefined} />}
      </div>
    </>
  );
}

function Quick({ k, twin }: { k: KanaEntry; twin?: KanaEntry }) {
  return (
    <aside className="card quick" aria-label={`Xem nhanh chữ ${k.symbol}`} aria-live="polite">
      <div className="word"><p className="meaning">{k.romaji}</p>{twin && <p className="muted">Hiragana: <b lang="ja">{twin.symbol}</b></p>}<Listen src={k.audio} auto label={`Nghe ${k.romaji}`} /></div>
      <div className="quick-glyph"><Glyph symbol={k.symbol} /></div>
      <div className="two-buttons">
        <Link className="button secondary" href={charHref(k.script, k.symbol)}>Chi tiết</Link>
        <Link className="button" href={practiceHref(k.script, writable(k.symbol) ? [k.symbol] : parts(k.symbol))}>Luyện viết</Link>
      </div>
    </aside>
  );
}

/** Các chữ viết riêng tạo nên một âm ghép. ゃ nhỏ viết như や. */
const parts = (symbol: string) => [...symbol].map((c) => (/[ぁぃぅぇぉゃゅょァィゥェォャュョ]/.test(c) ? String.fromCharCode(c.charCodeAt(0) + 1) : c));

/** Mức nhớ đọc và viết của một chữ. */
export function CharacterCards({ cards }: Pick<Character, "cards">) {
  if (!cards.read && !cards.write) return <p className="schedule">Chưa học. Viết đúng chữ này một lần thì chữ vào lịch ôn.</p>;
  return <dl className="facts"><div className="fact"><dt>Đọc</dt><dd>{describe(cards.read)}</dd></div>{cards.write && <div className="fact"><dt>Viết</dt><dd>{describe(cards.write)}</dd></div>}</dl>;
}

/** Từ ví dụ ở cấp đang học. Chưa có thì ẩn cả phần. */
export function CharacterWords({ title, words }: { title: string; words: Character["words"] }) {
  if (words.length === 0) return null;
  return (
    <><h2>{title}</h2><ul className="rows">
      {words.map((w) => <li key={w.id} className="with-listen"><Link className="row" href={`/ja/vocabulary/${w.id}`}><b lang="ja">{w.written}</b>{w.kana !== w.written && <span lang="ja">{w.kana}</span>}<span className="muted">{w.vi}</span></Link><Listen src={w.audio} label={`Nghe ${w.kana}`} /></li>)}
    </ul></>
  );
}

/** JA-07, JA-10. Chi tiết một chữ Kana. */
export function KanaPage({ script }: { script: Script }) {
  const { char } = useParams<{ char: string }>();
  const symbol = decodeURIComponent(char);
  return (
    <Study<{ items: KanaEntry[] }> lang="ja" path="/kana">
      {({ items }) => {
        const mine = items.filter((k) => k.script === script), at = mine.findIndex((k) => k.symbol === symbol);
        if (at < 0) notFound();
        return <Detail key={symbol} k={mine[at]!} all={items} before={mine[at - 1]} after={mine[at + 1]} />;
      }}
    </Study>
  );
}

function Detail({ k, all, before, after }: { k: KanaEntry; all: KanaEntry[]; before?: KanaEntry; after?: KanaEntry }) {
  const { template } = useTemplates(writable(k.symbol) ? [k.symbol] : []);
  const rivals = Object.keys(template(k.symbol)?.rivals ?? {}).flatMap((s) => all.filter((o) => o.symbol === s));
  const twin = sameSound(k, all), name = scriptNames[k.script];
  return (
    <article className="character-page">
      <title>{`${k.symbol} (${k.romaji}) | ${name} | LangLoop`}</title>
      <Link className="back" href={`/ja/${k.script}`}>Về bảng {name}</Link>
      <div className="character-layout">
        <div className="card"><Glyph symbol={k.symbol} /></div>
        <div className="character-info">
          <div className="word"><h1>{name}: {k.romaji}</h1><Listen src={k.audio} auto label={`Nghe ${k.romaji}`} /></div>
          {notes[k.symbol] && <p>{notes[k.symbol]}</p>}
          <CharacterCards cards={k.cards} />
          {k.mnemonicVi && <><h2>Mẹo nhớ</h2><p>{k.mnemonicVi}</p></>}
          {!writable(k.symbol) && <p>Ghép từ {parts(k.symbol).map((p, i) => <span key={p}>{i > 0 && " và "}<Link href={charHref(k.script, p)} lang="ja">{p}</Link></span>)}. Chữ sau viết nhỏ hơn.</p>}
          {rivals.length > 0 && (
            <><h2>Dễ nhầm với</h2>
              <ul className="glyph-row">{[k, ...rivals].map((o) => <li key={o.id}><Link href={charHref(o.script, o.symbol)} aria-current={o === k ? "page" : undefined}><span lang="ja">{o.symbol}</span><small>{o.romaji}</small></Link></li>)}</ul>
              <Link className="more" href={practiceHref(k.script, [k, ...rivals].map((o) => o.symbol))}>Luyện viết các chữ này liền nhau</Link></>
          )}
          <CharacterWords title={k.script === "katakana" ? "Từ mượn" : "Từ ví dụ"} words={k.words} />
          {twin && <p>{scriptNames[twin.script]} cùng âm: <Link href={charHref(twin.script, twin.symbol)} lang="ja">{twin.symbol}</Link></p>}
          <Link className="button wide-button" href={practiceHref(k.script, writable(k.symbol) ? [k.symbol] : parts(k.symbol))}><PenLine size={20} aria-hidden />Luyện viết</Link>
          <nav className="neighbours" aria-label="Chữ trước và sau">
            {before ? <Link className="more" href={charHref(before.script, before.symbol)}><ChevronLeft size={20} aria-hidden />Trước: <span lang="ja">{before.symbol}</span></Link> : <span />}
            {after && <Link className="more" href={charHref(after.script, after.symbol)}>Sau: <span lang="ja">{after.symbol}</span><ChevronRight size={20} aria-hidden /></Link>}
          </nav>
          <StrokeSource />
        </div>
      </div>
    </article>
  );
}

/** Chữ có cách đọc khác với cách ghi romaji. */
const notes: Record<string, string> = {
  を: "Đọc như お. Chỉ dùng làm trợ từ, gõ bằng wo.", ヲ: "Đọc như オ. Rất ít gặp.",
  は: "Khi làm trợ từ thì đọc là wa.", へ: "Khi làm trợ từ thì đọc là e.",
  ぢ: "Đọc như じ. Ít gặp hơn じ nhiều.", づ: "Đọc như ず. Ít gặp hơn ず nhiều.", ヂ: "Đọc như ジ. Rất ít gặp.", ヅ: "Đọc như ズ. Rất ít gặp.",
};
