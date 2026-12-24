"use client";
import { Check, X } from "lucide-react";
import Link from "next/link";
import { useRouter } from "next/navigation";
import { useEffect, useRef, useState } from "react";
import type { Stroke } from "@langloop/stroke-core";
import { scoreJa, type Result } from "@langloop/stroke-ja";
import { useSession } from "../../account/session";
import { Study } from "../../study/load";
import { PlayerHead } from "../../study/player";
import { when } from "../../study/schedule";
import { chime, Listen } from "../../study/sound";
import { enqueue, flush, pending, reviewedCards } from "../../study/store";
import { Mascot } from "../../ui/state";
import { WritingResult } from "./feedback";
import { dueText, scriptNames } from "./script";
import { useTemplates, WritingCanvas, type Template } from "./strokes";
import type { ScriptCard, ScriptDue } from "./study";

/** Hệ thống tự xếp lịch: đúng là Nhớ, đúng nhờ gợi ý hoặc viết lại là Khó, sai là Quên. */
const forgot = 1, hard = 2, good = 3;

/** JA-16. Ôn chữ: nhìn chữ chọn cách đọc, và viết chữ từ cách đọc. */
export function ScriptReview() {
  const [round, setRound] = useState(0);
  const { user } = useSession();
  return (
    <Study<ScriptDue> lang="ja" path="/script/reviews/due" key={round}>
      {(session) => {
        const waiting = reviewedCards(user.id);
        return <Review key={round} session={session} due={session.cards.filter((c) => !waiting.has(c.cardId))} onMore={() => setRound(round + 1)} />;
      }}
    </Study>
  );
}

const symbolOf = (c: ScriptCard) => (c.kana ?? c.kanji)!.symbol;

function Review({ session, due, onMore }: { session: ScriptDue; due: ScriptCard[]; onMore: () => void }) {
  const { user } = useSession();
  const router = useRouter();
  const [cards] = useState(due);
  const [index, setIndex] = useState(0);
  const [right, setRight] = useState(0);
  const [rated, setRated] = useState(0);
  const { state, template } = useTemplates([...new Set(cards.filter((c) => c.kind === "write").map(symbolOf))]);
  const card = cards[index];
  const rate = (rating: number, usedHint = false) => {
    enqueue(user.id, { lang: "ja", review: { id: crypto.randomUUID(), cardId: card!.cardId, rating, reviewedAt: new Date().toISOString(), usedHint } });
    void flush(user.id);
    if (user.settings.soundEffects) chime(rating > forgot);
    setRated(rated + 1);
    if (rating > forgot) setRight(right + 1);
  };
  const next = () => { setIndex(index + 1); window.scrollTo(0, 0); };
  if (!card) return <Done nextAt={session.nextAt} rated={rated} right={right} more={session.total > session.cards.length} onMore={onMore} />;
  const script = card.kana?.script ?? "kanji";
  return (
    <div className="player writing-player" data-center="ja">
      <title>Ôn chữ | LangLoop</title>
      <PlayerHead index={index} total={cards.length} label="Tiến độ ôn chữ" onLeave={() => router.push("/ja/writing")} />
      <main className="stage" key={card.cardId}>
        <p className="stage-name">{scriptNames[script]}<span className="muted">Hôm nay: {dueText(session)}</span></p>
        {card.kind === "read" ? <ReadCard card={card} onRate={rate} onNext={next} />
          : state === "loading" ? <p className="loading" role="status">Đang tải nét mẫu…</p>
          : <WriteCard card={card} template={template(symbolOf(card))} onRate={rate} onNext={next} />}
      </main>
    </div>
  );
}

function ReadCard({ card, onRate, onNext }: { card: ScriptCard; onRate: (rating: number) => void; onNext: () => void }) {
  const { options, answer } = card.reading!;
  const [chosen, setChosen] = useState<string | null>(null);
  const choose = (o: string) => { if (chosen !== null) return; setChosen(o); onRate(o === answer ? good : forgot); };
  const keys = useRef<(e: KeyboardEvent) => void>(() => {});
  keys.current = (e) => {
    const option = options[Number(e.key) - 1];
    if (option && !e.metaKey && !e.ctrlKey && !e.altKey) choose(option);
  };
  useEffect(() => {
    const press = (e: KeyboardEvent) => keys.current(e);
    document.addEventListener("keydown", press);
    return () => document.removeEventListener("keydown", press);
  }, []);
  return (
    <>
      <div className="flashcard"><p lang="ja" className="big-glyph">{symbolOf(card)}</p><h1 className="ask">{card.kana ? "Đọc là gì?" : "Âm Hán Việt và nghĩa là gì?"}</h1></div>
      <div className="answer-bar">
        <div className={card.kana ? "reading-options" : "reading-options long"} role="group" aria-label="Các lựa chọn">
          {options.map((o, i) => (
            <button key={o} type="button" className="token" disabled={chosen !== null} onClick={() => choose(o)}
              data-mark={chosen === null ? undefined : o === answer ? "right" : o === chosen ? "wrong" : undefined}><span className="key" aria-hidden>{i + 1}</span>{o}</button>
          ))}
        </div>
        {chosen !== null && (
          <>
            <div role="status"><p className="verdict" data-ok={chosen === answer}>{chosen === answer ? <Check aria-hidden /> : <X aria-hidden />}{chosen === answer ? "Đúng rồi!" : `Đáp án: ${answer}`}</p></div>
            <Listen src={card.kana?.audio ?? ""} auto label="Nghe chữ này" />
            <button type="button" className="button wide-button" autoFocus onClick={onNext}>Tiếp tục</button>
          </>
        )}
      </div>
    </>
  );
}

function WriteCard({ card, template, onRate, onNext }: { card: ScriptCard; template: Template | null; onRate: (rating: number, usedHint?: boolean) => void; onNext: () => void }) {
  const symbol = symbolOf(card);
  const [written, setWritten] = useState<Stroke[]>([]);
  const [hint, setHint] = useState(false);
  const [helped, setHelped] = useState(false);
  const [first, setFirst] = useState(true);
  const [result, setResult] = useState<Result | null>(null);
  const check = (strokes: Stroke[]) => {
    const r = scoreJa(symbol, strokes, template!.strokes, template!.rivals);
    setResult(r);
    if (r.accepted) onRate(first ? good : hard, helped);
    else if (!first) onRate(forgot);
  };
  const add = (s: Stroke) => {
    const next = [...written, s];
    setHint(false);
    setWritten(next);
    if (card.kana && next.length === template?.strokes.length) check(next);
  };
  return (
    <>
      <div className="word">
        <h1 className="ask">{card.kana ? <>Viết chữ {scriptNames[card.kana.script]} <b>{card.kana.romaji}</b></> : <>Viết Kanji <b>{card.kanji!.hanViet}</b>: {card.kanji!.vi}</>}</h1>
        <Listen src={card.kana?.audio ?? ""} auto label="Nghe chữ này" />
      </div>
      {!template ? (
        <>
          <p className="hint">Chưa tải được nét mẫu nên chưa chấm được chữ này. Chữ vẫn nằm trong lịch ôn.</p>
          <div className="answer-bar"><button type="button" className="button wide-button" onClick={onNext}>Chữ kế tiếp</button></div>
        </>
      ) : result ? (
        <>
          <WritingResult symbol={symbol} written={written} template={template.strokes} result={result} />
          <div className="answer-bar">
            {result.accepted || !first
              ? <button type="button" className="button wide-button" autoFocus onClick={onNext}>Tiếp tục</button>
              : <button type="button" className="button wide-button" autoFocus onClick={() => { setFirst(false); setWritten([]); setResult(null); }}>Viết lại một lần</button>}
          </div>
        </>
      ) : (
        <>
          <WritingCanvas symbol={card.kana?.romaji ?? card.kanji!.vi} strokes={written} onStroke={add} grid hint={hint ? template.strokes[written.length] : null} />
          <div className="writing-tools">
            <button type="button" className="toggle" disabled={!written.length} onClick={() => setWritten([])}>Xóa</button>
            <button type="button" className="toggle" disabled={hint || written.length >= template.strokes.length} onClick={() => { setHint(true); setHelped(true); }}>Gợi ý nét</button>
          </div>
          <div className="answer-bar two-buttons">
            <button type="button" className="button secondary" onClick={onNext}>Không viết được lúc này</button>
            <button type="button" className="button" disabled={!written.length} onClick={() => check(written)}>Kiểm tra</button>
          </div>
        </>
      )}
    </>
  );
}

function Done({ nextAt, rated, right, more, onMore }: { nextAt: string | null; rated: number; right: number; more: boolean; onMore: () => void }) {
  const { user } = useSession();
  const [waiting, setWaiting] = useState(false);
  useEffect(() => { void flush(user.id).then(() => setWaiting(pending(user.id).length > 0)); }, []);
  return (
    <div className="player" data-center="ja">
      <title>Ôn chữ | LangLoop</title>
      <main className="stage summary">
        <div className="intro">
          <span className={rated ? "halo cheer" : "halo"}><Mascot lang="ja" size={150} /></span>
          <h1>{rated ? "Xong một phiên ôn chữ!" : "Chưa có chữ cần ôn"}</h1>
          {rated > 0 && <p className="result-score">Nhớ {right}/{rated} thẻ</p>}
          {!rated && nextAt && <p>Chữ kế tiếp {when(nextAt)}.</p>}
          {waiting && <p className="muted" role="status">Kết quả đã lưu trên máy này và sẽ được gửi khi có mạng.</p>}
        </div>
        <div className="answer-bar stack">
          {more && <button type="button" className="button wide-button" onClick={onMore}>Ôn tiếp</button>}
          <Link className={more ? "button text wide-button" : "button wide-button"} href="/ja/writing">Về Nhà chữ viết</Link>
        </div>
      </main>
    </div>
  );
}
