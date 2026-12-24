"use client";
import { Eraser, Grid2x2, Lightbulb, Undo2 } from "lucide-react";
import Link from "next/link";
import { useRouter, useSearchParams } from "next/navigation";
import { Suspense, useEffect, useRef, useState, type ReactNode } from "react";
import type { Stroke } from "@langloop/stroke-core";
import { scoreJa, SCORER_VERSION, traceJa, type Result } from "@langloop/stroke-ja";
import { useSession } from "../../account/session";
import { Study } from "../../study/load";
import { PlayerHead } from "../../study/player";
import { chime, Listen } from "../../study/sound";
import { enqueue, flush, pending } from "../../study/store";
import { Mascot } from "../../ui/state";
import { WritingResult } from "./feedback";
import { charHref, scriptNames, writable } from "./script";
import { StrokeOrder, useTemplates, WritingCanvas, type Template } from "./strokes";
import type { KanaEntry, KanjiEntry, Script } from "./study";

/** Một chữ cần luyện, đã bỏ phần khác nhau giữa Kana và Kanji. */
interface Item { id: string; symbol: string; prompt: ReactNode; audio: string; info?: ReactNode }
interface Outcome { passed: boolean; tries: number }

const steps = ["Xem nét", "Tô theo", "Tự viết"] as const;
/** Sai chừng này lần thì đề nghị quay lại bước tô. */
const tiring = 3;

/** JA-08, JA-11. Luyện viết Kana theo hàng: viết đủ nét thì tự chấm, đúng thì tự sang chữ kế. */
export const KanaPractice = ({ script }: { script: Script }) => (
  <Suspense><Loader<KanaEntry> path="/kana" script={script} find={(k) => k.script === script && writable(k.symbol)}
    item={(k) => ({ id: k.id, symbol: k.symbol, audio: k.audio, prompt: <>Viết chữ <b>{k.romaji}</b></> })} /></Suspense>
);

/** JA-14. Luyện viết Kanji qua ba bước bớt dần trợ giúp. */
export const KanjiPractice = () => (
  <Suspense><Loader<KanjiEntry> path="/kanji" script="kanji" find={() => true}
    item={(k) => ({
      id: k.id, symbol: k.symbol, audio: "", prompt: <><b>{k.hanViet}</b>: {k.vi}</>,
      info: <p className="muted">Âm On: <span lang="ja">{k.on.join("、") || "Không có"}</span>. Âm Kun: <span lang="ja">{k.kun.join("、") || "Không có"}</span>. Bộ <span lang="ja">{k.radical}</span>, {k.strokeCount} nét.</p>,
    })} /></Suspense>
);

function Loader<T extends { symbol: string }>({ path, script, find, item }: { path: string; script: Script | "kanji"; find: (k: T) => boolean; item: (k: T) => Item }) {
  const wanted = useSearchParams().get("chars") ?? "";
  return (
    <Study<{ items: T[] }> lang="ja" path={path}>
      {({ items }) => {
        const chosen = [...wanted].flatMap((c) => items.filter((k) => k.symbol === c && find(k)));
        return <Session key={wanted} script={script} items={(chosen.length ? chosen : items.filter(find).slice(0, 5)).map(item)} />;
      }}
    </Study>
  );
}

function Session({ script, items }: { script: Script | "kanji"; items: Item[] }) {
  const router = useRouter();
  const { state, template } = useTemplates(items.map((i) => i.symbol));
  const [queue, setQueue] = useState(items);
  const [index, setIndex] = useState(0);
  const [outcomes, setOutcomes] = useState<Record<string, Outcome>>({});
  const home = `/ja/${script}`;
  const current = queue[index];
  const finish = (outcome: Outcome | null) => {
    if (outcome && current) setOutcomes({ ...outcomes, [current.symbol]: outcome });
    setIndex(index + 1);
    window.scrollTo(0, 0);
  };
  const again = (symbols: string[]) => { setQueue(items.filter((i) => symbols.includes(i.symbol))); setOutcomes({}); setIndex(0); };
  if (!current) return <Finished script={script} items={queue} outcomes={outcomes} home={home} onAgain={again} />;
  return (
    <div className="player writing-player" data-center="ja">
      <title>{`Luyện viết ${scriptNames[script]} | LangLoop`}</title>
      <PlayerHead index={index} total={queue.length} label="Tiến độ luyện viết" onLeave={() => router.push(home)} />
      <main className="stage" key={current.symbol}>
        {queue.length > 1 && <ol className="char-strip" aria-label="Chữ trong lượt này">{queue.map((i, n) => <li key={i.symbol} lang="ja" aria-current={n === index ? "step" : undefined} data-done={outcomes[i.symbol]?.passed || undefined}>{i.symbol}</li>)}</ol>}
        <div className="word"><h1 className="ask">{current.prompt}</h1><Listen src={current.audio} auto label="Nghe chữ này" /></div>
        {current.info}
        {state === "loading" ? <p className="loading" role="status">Đang tải nét mẫu…</p>
          : template(current.symbol) ? <Writer item={current} template={template(current.symbol)!} guided={script === "kanji"} onDone={finish} />
          : <FreeWriter item={current} failed={state === "failed"} onDone={() => finish(null)} />}
      </main>
    </div>
  );
}

function Writer({ item, template, guided, onDone }: { item: Item; template: Template; guided: boolean; onDone: (o: Outcome | null) => void }) {
  const { user } = useSession();
  const { strokes: model, rivals, version } = template;
  const [step, setStep] = useState(guided ? 0 : 2);
  const [written, setWritten] = useState<Stroke[]>([]);
  const [ghost, setGhost] = useState(!guided);
  const [grid, setGrid] = useState(true);
  const [hint, setHint] = useState(false);
  const [note, setNote] = useState("");
  const [result, setResult] = useState<Result | null>(null);
  const tries = useRef(0), helped = useRef(false), issues = useRef<string[]>([]), sent = useRef(false);

  /** Gửi một kết quả cho mỗi chữ: lúc viết đạt, hoặc lúc bỏ qua sau khi đã thử. */
  const send = (passed: boolean) => {
    if (sent.current || tries.current === 0) return;
    sent.current = true;
    enqueue(user.id, {
      lang: "ja",
      handwriting: {
        id: crypto.randomUUID(), itemId: item.id, passed, usedHint: helped.current, tries: tries.current, issues: issues.current,
        evaluatorVersion: SCORER_VERSION, strokeDataVersion: version, writtenAt: new Date().toISOString(),
      },
    });
    void flush(user.id);
  };
  const done = () => { const passed = result?.accepted ?? false; send(passed); onDone(tries.current ? { passed, tries: tries.current } : null); };
  const latest = useRef(done);
  latest.current = done;
  useEffect(() => {
    // Kana viết đúng thì tự sang chữ kế. Kanji để người học xem kết quả.
    if (!result?.accepted || guided) return;
    const timer = setTimeout(() => latest.current(), 1400);
    return () => clearTimeout(timer);
  }, [result, guided]);

  const reset = () => { setWritten([]); setResult(null); setHint(false); setNote(""); };
  const go = (to: number) => { reset(); setStep(to); };
  const check = (strokes: Stroke[]) => {
    const r = scoreJa(item.symbol, strokes, model, rivals);
    tries.current++;
    if (ghost && !guided) helped.current = true;
    if (tries.current === 1) issues.current = [...new Set(r.issues.map((i) => i.kind))];
    if (r.accepted) send(true);
    if (user.settings.soundEffects) chime(r.accepted);
    setResult(r);
  };
  const add = (s: Stroke) => {
    if (step === 1) {
      const t = traceJa(s, model, written.length);
      if (t.kind !== "dung") {
        return setNote({ "sai-thu-tu": `Đó là nét ${(t.kind === "sai-thu-tu" ? t.template : 0) + 1}. Tô nét ${written.length + 1} trước nhé.`, "sai-huong": `Nét ${written.length + 1} bắt đầu từ đầu có đánh số.`, "chua-sat": `Tô sát nét mờ số ${written.length + 1} hơn một chút.` }[t.kind]);
      }
    }
    const next = [...written, s];
    setNote("");
    setHint(false);
    setWritten(next);
    if (step === 2 && !guided && next.length === model.length) check(next);
  };
  const traced = step === 1 && written.length === model.length;

  return (
    <>
      {guided && (
        <ol className="writing-steps">
          {steps.map((name, i) => <li key={name}><button type="button" className="toggle" aria-current={i === step ? "step" : undefined} onClick={() => go(i)}>{i + 1}. {name}</button></li>)}
        </ol>
      )}
      {step === 0 && (
        <>
          <StrokeOrder symbol={item.symbol} strokes={model} />
          <div className="answer-bar"><button type="button" className="button wide-button" onClick={() => go(1)}>Tô theo</button></div>
        </>
      )}
      {step > 0 && !result && (
        <>
          <p className="muted" aria-live="polite">{traced ? "Tô xong rồi. Giờ thử viết mà không nhìn nét mờ." : `Nét ${Math.min(written.length + 1, model.length)}/${model.length}`}</p>
          <WritingCanvas symbol={item.symbol} strokes={written} onStroke={add} grid={grid} disabled={traced}
            ghost={step === 1 || (!guided && ghost) ? model : undefined} hint={hint ? model[written.length] : null} />
          <p className="error" role="alert">{note}</p>
          <div className="writing-tools">
            {guided && step === 2 && <button type="button" className="toggle" disabled={!written.length} onClick={() => setWritten(written.slice(0, -1))}><Undo2 size={18} aria-hidden />Hoàn tác</button>}
            <button type="button" className="toggle" disabled={!written.length} onClick={reset}><Eraser size={18} aria-hidden />Xóa</button>
            {!guided && <button type="button" className="toggle" aria-pressed={ghost} onClick={() => setGhost(!ghost)}>Hiện nét mờ</button>}
            {step === 2 && (guided || !ghost) && <button type="button" className="toggle" disabled={hint || written.length >= model.length} onClick={() => { helped.current = true; setHint(true); }}><Lightbulb size={18} aria-hidden />Gợi ý nét</button>}
            <button type="button" className="toggle" aria-pressed={grid} onClick={() => setGrid(!grid)}><Grid2x2 size={18} aria-hidden />Lưới</button>
          </div>
          <div className="answer-bar two-buttons">
            <button type="button" className="button secondary" onClick={done}>Bỏ qua</button>
            {step === 1
              ? <button type="button" className="button" disabled={!traced} onClick={() => go(2)}>Tự viết</button>
              : <button type="button" className="button" disabled={!written.length} onClick={() => check(written)}>Kiểm tra</button>}
          </div>
        </>
      )}
      {result && (
        <>
          <WritingResult symbol={item.symbol} written={written} template={model} result={result} />
          {!result.accepted && tries.current >= tiring && <p className="hint">Chữ này khó đấy. {guided ? <button type="button" className="link" onClick={() => go(1)}>Tô lại theo nét mờ</button> : <button type="button" className="link" onClick={() => { setGhost(true); reset(); }}>Bật nét mờ rồi viết lại</button>} hoặc sang chữ khác, hôm khác quay lại cũng được.</p>}
          <div className="answer-bar two-buttons">
            <button type="button" className={result.accepted ? "button secondary" : "button"} onClick={reset}>Viết lại</button>
            <button type="button" className={result.accepted ? "button" : "button secondary"} onClick={done}>Chữ kế tiếp</button>
          </div>
        </>
      )}
    </>
  );
}

/** Chữ chưa có mẫu nét: viết tự do rồi tự so, không chấm. */
function FreeWriter({ item, failed, onDone }: { item: Item; failed: boolean; onDone: () => void }) {
  const [written, setWritten] = useState<Stroke[]>([]);
  return (
    <>
      <p className="hint">{failed ? "Chưa tải được nét mẫu." : "Chữ này chưa có nét mẫu."} Bạn cứ viết theo chữ bên dưới rồi tự so, LangLoop không chấm.</p>
      <p lang="ja" className="big-glyph">{item.symbol}</p>
      <WritingCanvas symbol={item.symbol} strokes={written} onStroke={(s) => setWritten([...written, s])} grid />
      <div className="answer-bar two-buttons">
        <button type="button" className="button secondary" disabled={!written.length} onClick={() => setWritten([])}>Xóa</button>
        <button type="button" className="button" onClick={onDone}>Chữ kế tiếp</button>
      </div>
    </>
  );
}

/** Hết lượt: chữ nào viết đúng ngay, chữ nào nên viết lại. */
function Finished({ script, items, outcomes, home, onAgain }: { script: Script | "kanji"; items: Item[]; outcomes: Record<string, Outcome>; home: string; onAgain: (symbols: string[]) => void }) {
  const { user } = useSession();
  const [waiting, setWaiting] = useState(false);
  useEffect(() => { void flush(user.id).then(() => setWaiting(pending(user.id).length > 0)); }, []);
  const passed = items.filter((i) => outcomes[i.symbol]?.passed);
  const weak = items.filter((i) => !outcomes[i.symbol]?.passed || outcomes[i.symbol]!.tries > 1);
  return (
    <div className="player" data-center="ja">
      <title>Kết quả luyện viết | LangLoop</title>
      <main className="stage summary">
        <div className="intro">
          <span className={passed.length ? "halo cheer" : "halo"}><Mascot lang="ja" size={150} /></span>
          <h1>Xong lượt luyện viết!</h1>
          <p className="result-score">Viết đúng {passed.length}/{items.length} chữ</p>
          {passed.length > 0 && <p>Các chữ viết đúng đã vào lịch ôn đọc và viết, bắt đầu từ ngày mai.</p>}
          {waiting && <p className="muted" role="status">Kết quả đã lưu trên máy này và sẽ được gửi khi có mạng.</p>}
        </div>
        {weak.length > 0 && (
          <section className="card"><h2>Nên viết lại</h2>
            <ul className="glyph-row">{weak.map((i) => <li key={i.symbol}><Link href={charHref(script, i.symbol)} lang="ja">{i.symbol}</Link></li>)}</ul>
          </section>
        )}
        <div className="answer-bar stack">
          {weak.length > 0 && <button type="button" className="button wide-button" onClick={() => onAgain(weak.map((i) => i.symbol))}>Viết lại {weak.length} chữ</button>}
          <Link className={weak.length ? "button text wide-button" : "button wide-button"} href={home}>Về {script === "kanji" ? "danh sách Kanji" : `bảng ${scriptNames[script]}`}</Link>
        </div>
      </main>
    </div>
  );
}
