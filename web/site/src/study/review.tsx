"use client";
import Link from "next/link";
import { useRouter } from "next/navigation";
import { useEffect, useRef, useState, type ReactNode } from "react";
import { useSession } from "../account/session";
import type { Lang } from "../centers/languages";
import { Mascot } from "../ui/state";
import { Study } from "./load";
import { PlayerHead } from "./player";
import { interval, when } from "./schedule";
import { stopSound } from "./sound";
import { enqueue, flush, pending, reviewedCards } from "./store";
import type { DueCard } from "./types";

/** Hai mặt của một thẻ, do từng ngôn ngữ vẽ. Mở gợi ý thì mức cao nhất là Khó. */
export interface Faces { front: ReactNode; ask: string; hints?: { label: string; view: ReactNode }[]; back: ReactNode }

interface Session<C> { total: number; nextAt: string | null; cards: C[] }
interface Props<C> { lang: Lang; faces: (card: C) => Faces }

const ratings = ["Quên", "Khó", "Nhớ", "Dễ"] as const;
const forgot = 1, hard = 2;

/** Màn ôn tập chung. Mỗi phiên tối đa 20 thẻ, hết phiên có thể ôn tiếp. */
export function ReviewPage<C extends DueCard>(props: Props<C>) {
  const [round, setRound] = useState(0);
  const { user } = useSession();
  return (
    <Study<Session<C>> lang={props.lang} path="/reviews/due" key={round}>
      {(session) => {
        // Thẻ vừa ôn mà máy chủ chưa nhận được thì không hỏi lại.
        const waiting = reviewedCards(user.id);
        return <Review {...props} key={round} cards={session.cards.filter((c) => !waiting.has(c.cardId))} nextAt={session.nextAt} more={session.total > session.cards.length} onMore={() => setRound(round + 1)} />;
      }}
    </Study>
  );
}

function Review<C extends DueCard>({ lang, faces, cards: due, nextAt, more, onMore }: Props<C> & { cards: C[]; nextAt: string | null; more: boolean; onMore: () => void }) {
  const { user } = useSession();
  const router = useRouter();
  const [cards] = useState(due);
  // Thẻ quên được xếp lại cuối phiên để ôn cho nhớ. Lượt lặp không đổi lịch nữa.
  const [queue, setQueue] = useState(() => cards.map((card) => ({ card, again: false })));
  const [index, setIndex] = useState(0);
  const [open, setOpen] = useState(false);
  const [hints, setHints] = useState<number[]>([]);
  const [firstTry, setFirstTry] = useState(0);
  const flip = useRef<HTMLButtonElement>(null);
  const home = `/${lang}`;
  const current = queue[index];

  const rate = (rating: number) => {
    if (!current) return;
    if (!current.again) {
      enqueue(user.id, { lang, review: { id: crypto.randomUUID(), cardId: current.card.cardId, rating, reviewedAt: new Date().toISOString(), usedHint: hints.length > 0 } });
      void flush(user.id);
      if (rating !== forgot) setFirstTry(firstTry + 1);
    }
    if (rating === forgot) setQueue([...queue, { card: current.card, again: true }]);
    setIndex(index + 1);
    setOpen(false);
    setHints([]);
    window.scrollTo(0, 0);
  };
  const locked = (rating: number) => hints.length > 0 && rating > hard;
  const keys = useRef<(event: KeyboardEvent) => void>(() => {});
  keys.current = (event) => {
    if (!current || event.metaKey || event.ctrlKey || event.altKey) return;
    const rating = Number(event.key);
    if (open && !current.again && rating >= 1 && rating <= 4 && !locked(rating)) rate(rating);
    if (!open && event.key === " " && !(event.target as Element).closest("button")) { event.preventDefault(); setOpen(true); }
  };
  useEffect(() => {
    const press = (event: KeyboardEvent) => keys.current(event);
    document.addEventListener("keydown", press);
    return () => { document.removeEventListener("keydown", press); stopSound(); };
  }, []);
  useEffect(() => { flip.current?.focus({ preventScroll: true }); }, [index]);

  if (!current) return <Done lang={lang} total={cards.length} firstTry={firstTry} nextAt={nextAt} more={more} onMore={onMore} />;
  const { front, ask, hints: tips = [], back } = faces(current.card);
  return (
    <div className="player" data-center={lang}>
      <title>Ôn tập | LangLoop</title>
      <PlayerHead index={index} total={queue.length} label="Tiến độ phiên ôn" onLeave={() => router.push(home)} />
      <main className="stage" key={index}>
        <p className="stage-name">{current.again ? "Ôn lại thẻ vừa quên" : "Ôn tập"}</p>
        {open ? <div className="lesson-card" role="status">{back}</div> : (
          <div className="flashcard">
            {front}
            <p className="muted">{ask}</p>
            {tips.map((h, i) => (hints.includes(i)
              ? <div key={h.label} role="status">{h.view}</div>
              : <button key={h.label} type="button" className="link" onClick={() => { setHints([...hints, i]); flip.current?.focus(); }}>{h.label}</button>))}
          </div>
        )}
        <div className="answer-bar">
          {!open && <button ref={flip} type="button" className="button wide-button" onClick={() => setOpen(true)}>Hiện đáp án</button>}
          {open && current.again && (
            <div className="two-buttons">
              <button type="button" className="button secondary" onClick={() => rate(forgot)}>Vẫn quên</button>
              <button type="button" className="button" autoFocus onClick={() => rate(hard)}>Đã nhớ</button>
            </div>
          )}
          {open && !current.again && (
            <>
              {hints.length > 0 && <p className="muted">Bạn đã mở gợi ý, nên mức cao nhất là Khó.</p>}
              <div className="ratings" role="group" aria-label="Bạn nhớ tới đâu?">
                {ratings.map((name, i) => (
                  <button key={name} type="button" className="button secondary" disabled={locked(i + 1)} onClick={() => rate(i + 1)}>
                    <span>{name}<small>{interval(current.card.days[i]!)}</small></span>
                  </button>
                ))}
              </div>
            </>
          )}
        </div>
      </main>
    </div>
  );
}

function Done({ lang, total, firstTry, nextAt, more, onMore }: { lang: Lang; total: number; firstTry: number; nextAt: string | null; more: boolean; onMore: () => void }) {
  const { user } = useSession();
  const [saved, setSaved] = useState<"sending" | "saved" | "waiting">("sending");
  useEffect(() => {
    const send = () => void flush(user.id).then(() => setSaved(pending(user.id).length > 0 ? "waiting" : "saved"));
    send();
    window.addEventListener("online", send);
    return () => window.removeEventListener("online", send);
  }, []);
  return (
    <div className="player" data-center={lang}>
      <title>Ôn tập | LangLoop</title>
      <main className="stage summary">
        <div className="intro">
          <span className={total > 0 ? "halo cheer" : "halo"}><Mascot lang={lang} size={150} /></span>
          <h1>{more ? "Xong một phiên ôn!" : "Hôm nay bạn đã ôn xong"}</h1>
          {total > 0 && <p className="result-score">Nhớ ngay {firstTry}/{total} thẻ</p>}
          {total === 0 && !more && nextAt && <p>Thẻ kế tiếp {when(nextAt)}.</p>}
          {total > 0 && <p className="muted" role="status">{{ sending: "Đang lưu kết quả…", saved: "Đã lưu kết quả.", waiting: "Kết quả đã lưu trên máy này và sẽ được gửi khi có mạng." }[saved]}</p>}
        </div>
        <div className="answer-bar stack">
          {more && <button type="button" className="button wide-button" onClick={onMore}>Ôn tiếp</button>}
          <Link className={more ? "button text wide-button" : "button wide-button"} href={`/${lang}`}>Về trang chủ</Link>
        </div>
      </main>
    </div>
  );
}
