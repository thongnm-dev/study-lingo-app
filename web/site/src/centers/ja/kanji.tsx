"use client";
import { PenLine, Search } from "lucide-react";
import Link from "next/link";
import { notFound, useParams } from "next/navigation";
import { useState } from "react";
import { Study } from "../../study/load";
import { describe, plain } from "../../study/schedule";
import { DraftTag, ProgressBar } from "../../study/unit";
import { Empty } from "../../ui/state";
import { CharacterCards, CharacterWords } from "./kana";
import { charHref, learned, practiceHref } from "./script";
import { Glyph, StrokeSource, useTemplates } from "./strokes";
import { lessonHref, type KanjiEntry } from "./study";

const groupings = [
  { id: "lesson", label: "Theo bài", of: (k: KanjiEntry) => k.lesson.titleVi, sort: false },
  { id: "radical", label: "Theo bộ thủ", of: (k: KanjiEntry) => `Bộ ${k.radical}`, sort: false },
  { id: "strokes", label: "Số nét", of: (k: KanjiEntry) => `${k.strokeCount} nét`, sort: true },
] as const;

/** Gom Kanji theo tên nhóm, nhóm nào gặp trước đứng trước. */
function grouped(list: KanjiEntry[], by: (typeof groupings)[number]) {
  const all = new Map<string, KanjiEntry[]>();
  for (const k of by.sort ? [...list].sort((a, b) => a.strokeCount - b.strokeCount) : list) all.set(by.of(k), [...(all.get(by.of(k)) ?? []), k]);
  return [...all];
}

/** JA-12. Danh mục Kanji của cấp đang học. */
export function KanjiList() {
  const [by, setBy] = useState<(typeof groupings)[number]>(groupings[0]);
  const [query, setQuery] = useState("");
  return (
    <>
      <title>Kanji | LangLoop</title>
      <Study<{ level: string; items: KanjiEntry[] }> lang="ja" path="/kanji">
        {({ level, items }) => {
          if (items.length === 0) return <><h1>Kanji {level}</h1><Empty lang="ja" title="Nội dung đang được soạn" action={<Link className="button secondary" href="/ja/hiragana">Mở bảng Hiragana</Link>}>Kanji {level} sẽ hiện ở đây khi giáo viên duyệt xong. Trong lúc chờ, bạn học Kana trước nhé.</Empty></>;
          const found = items.filter((k) => k.search.includes(plain(query)));
          return (
            <>
              <div><h1>Kanji {level}</h1><p className="muted">Xếp cấp theo LangLoop, JLPT không công bố danh sách Kanji chính thức.</p></div>
              <div className="filters">
                <label className="search"><Search size={20} aria-hidden /><span className="sr-only">Tìm Kanji</span>
                  <input type="search" placeholder="Tìm Kanji" value={query} autoCapitalize="none" autoCorrect="off" onChange={(e) => setQuery(e.target.value)} /></label>
                {groupings.map((g) => <button key={g.id} type="button" className="toggle" aria-pressed={g.id === by.id} onClick={() => setBy(g)}>{g.label}</button>)}
              </div>
              {found.length === 0 && <Empty lang="ja" title="Không thấy Kanji nào" action={<button type="button" className="button secondary" onClick={() => setQuery("")}>Xóa ô tìm</button>}>Bạn tìm được bằng nghĩa, âm Hán Việt, romaji hoặc chính chữ đó.</Empty>}
              <div className="columns">
                {grouped(found, by).map(([title, list]) => (
                  <section key={title} className="card">
                    <h2>{title}</h2>
                    <ProgressBar progress={{ done: learned(list), total: list.length }} label={`Đã học trong ${title}`} />
                    <ul className="glyph-row kanji-row">
                      {list.map((k) => <li key={k.id}><Link href={charHref("kanji", k.symbol)} data-strength={k.cards.read?.strength}><span lang="ja">{k.symbol}</span><small>{k.hanViet}</small><span className="sr-only">{k.vi}. {describe(k.cards.read)}</span></Link></li>)}
                    </ul>
                    <Link className="button secondary" href={practiceHref("kanji", list.map((k) => k.symbol))}><PenLine size={20} aria-hidden />Luyện viết nhóm này</Link>
                  </section>
                ))}
              </div>
            </>
          );
        }}
      </Study>
    </>
  );
}

/** JA-13. Chi tiết một Kanji. */
export function KanjiPage() {
  const { char } = useParams<{ char: string }>();
  const symbol = decodeURIComponent(char);
  return (
    <Study<{ level: string; items: KanjiEntry[] }> lang="ja" path="/kanji">
      {({ level, items }) => {
        const k = items.find((i) => i.symbol === symbol);
        if (!k) notFound();
        return <Detail key={symbol} k={k} level={level} all={items} />;
      }}
    </Study>
  );
}

const Reading = ({ name, list }: { name: string; list: string[] }) => <div className="fact"><dt>{name}</dt><dd lang={list.length ? "ja" : undefined}>{list.join("、") || "Không có"}</dd></div>;

function Detail({ k, level, all }: { k: KanjiEntry; level: string; all: KanjiEntry[] }) {
  const { template } = useTemplates([k.symbol]);
  const rivals = Object.keys(template(k.symbol)?.rivals ?? {}).map((s) => all.find((o) => o.symbol === s) ?? { symbol: s, hanViet: "" });
  return (
    <article className="character-page">
      <title>{`${k.symbol} (${k.hanViet}) | Kanji | LangLoop`}</title>
      <Link className="back" href="/ja/kanji">Về danh sách Kanji</Link>
      <div className="character-layout">
        <div className="card"><Glyph symbol={k.symbol} /></div>
        <div className="character-info">
          <DraftTag draft={k.lesson.draft} />
          <div><h1>{k.hanViet}</h1><p className="meaning">{k.vi}</p></div>
          <dl className="facts">
            <Reading name="Âm On" list={k.on} /><Reading name="Âm Kun" list={k.kun} />
            <div className="fact"><dt>Bộ thủ</dt><dd lang="ja">{k.radical}</dd></div><div className="fact"><dt>Số nét</dt><dd>{k.strokeCount}</dd></div>
            <div className="fact"><dt>Cấp</dt><dd>{level} (LangLoop)</dd></div>
          </dl>
          <CharacterCards cards={k.cards} />
          {rivals.length > 0 && (
            <><h2>Dễ nhầm với</h2>
              <ul className="glyph-row">{rivals.map((r) => <li key={r.symbol}>{r.hanViet ? <Link href={charHref("kanji", r.symbol)}><span lang="ja">{r.symbol}</span><small>{r.hanViet}</small></Link> : <span lang="ja">{r.symbol}</span>}</li>)}</ul></>
          )}
          <CharacterWords title="Từ ví dụ" words={k.words} />
          <div className="entry-actions">
            <Link className="button" href={practiceHref("kanji", [k.symbol])}><PenLine size={20} aria-hidden />Luyện viết</Link>
            {k.lesson.state === "locked" ? <p className="muted">Có trong bài &ldquo;{k.lesson.titleVi}&rdquo;, sẽ mở khi bạn học tới.</p> : <Link className="button secondary" href={lessonHref(k.lesson.id)}>Mở bài: {k.lesson.titleVi}</Link>}
          </div>
          <StrokeSource />
        </div>
      </div>
    </article>
  );
}
