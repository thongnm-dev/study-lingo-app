"use client";
import type { Point, Stroke } from "@langloop/stroke-core";
import type { Rivals } from "@langloop/stroke-ja";
import { Pause, Play, StepForward, Turtle } from "lucide-react";
import { useEffect, useRef, useState, type CSSProperties, type PointerEvent } from "react";
import { call } from "../../account/api";

interface StrokeData { version: string; rivals: Record<string, string[]>; chars: Record<string, [number, number][][]> }
/** Mẫu nét của một chữ. rivals là mẫu của các chữ dễ nhầm. */
export interface Template { strokes: Stroke[]; rivals: Rivals; version: string }

/** Mẫu đã tải trong lần mở trang này. null nghĩa là máy chủ chưa có dữ liệu của chữ. */
const loaded = new Map<string, Template | null>();

async function load(symbols: string[]) {
  const wanted = symbols.filter((s) => !loaded.has(s));
  if (wanted.length === 0) return;
  const { version, rivals, chars } = await call<StrokeData>("GET", `/ja/strokes?symbols=${encodeURIComponent(wanted.join(""))}`);
  const read = (symbol: string): Stroke[] => chars[symbol]!.map((s) => s.map(([x, y]) => ({ x, y })));
  for (const s of wanted) {
    loaded.set(s, chars[s] ? { version, strokes: read(s), rivals: Object.fromEntries((rivals[s] ?? []).map((r) => [r, read(r)])) } : null);
  }
}

/** Tải mẫu nét. Lỗi mạng thì chữ vẫn hiện bằng phông chữ, chỉ mất phần phát nét. */
export function useTemplates(symbols: string[]) {
  const key = symbols.join("");
  const [state, setState] = useState<"loading" | "ready" | "failed">("loading");
  useEffect(() => {
    let live = true;
    setState("loading");
    load([...key]).then(() => live && setState("ready"), () => live && setState("failed"));
    return () => { live = false; };
  }, [key]);
  return { state, template: (symbol: string) => loaded.get(symbol) ?? null };
}

const size = 100;
const path = (s: Stroke) => s.map((p, i) => `${i ? "L" : "M"}${(p.x * size).toFixed(1)} ${(p.y * size).toFixed(1)}`).join("");

function Grid() {
  return <path className="grid-lines" d={`M50 0V${size}M0 50H${size}`} />;
}
/** Số đặt lùi về sau điểm đầu nét, để hai nét cùng điểm đầu không đè số lên nhau. */
function Numbers({ strokes }: { strokes: Stroke[] }) {
  return strokes.map((s, i) => {
    const from = s[0]!, to = s[Math.min(3, s.length - 1)]!, long = Math.hypot(to.x - from.x, to.y - from.y) || 1;
    return <text key={i} className="stroke-number" x={from.x * size - (6 * (to.x - from.x)) / long} y={from.y * size - (6 * (to.y - from.y)) / long}>{i + 1}</text>;
  });
}

interface Shown { count: number; animated: boolean; run: number }

/** Chữ mẫu có số thứ tự nét, phát cả chữ hoặc từng nét. */
export function StrokeOrder({ symbol, strokes, focus }: { symbol: string; strokes: Stroke[]; focus?: number | null }) {
  const [shown, setShown] = useState<Shown>({ count: strokes.length, animated: false, run: 0 });
  const [slow, setSlow] = useState(false);
  const [playing, setPlaying] = useState(false);
  const pace = slow ? 1.4 : 0.7;
  useEffect(() => {
    if (!playing) return;
    const timer = setTimeout(() => (shown.count < strokes.length ? setShown({ ...shown, count: shown.count + 1 }) : setPlaying(false)), pace * 1000);
    return () => clearTimeout(timer);
  }, [playing, shown, pace]);
  const play = () => { setPlaying(!playing); if (!playing) setShown({ count: 1, animated: true, run: shown.run + 1 }); };
  const step = () => { setPlaying(false); setShown({ count: (shown.count % strokes.length) + 1, animated: true, run: shown.run + 1 }); };
  return (
    <div className="stroke-order">
      <svg viewBox={`0 0 ${size} ${size}`} role="img" aria-label={`Chữ ${symbol}, ${strokes.length} nét, có số thứ tự nét`}>
        <Grid />
        {strokes.map((s, i) => <path key={i} className="ink ghost" d={path(s)} />)}
        {strokes.slice(0, shown.count).map((s, i) => (
          <path key={`${shown.run}-${i}`} d={path(s)} pathLength={1} data-focus={focus === i || undefined}
            className={shown.animated && i === shown.count - 1 ? "ink drawing" : "ink"} style={{ "--pace": `${pace * 0.85}s` } as CSSProperties} />
        ))}
        <Numbers strokes={strokes} />
      </svg>
      <div className="stroke-tools">
        <button type="button" className="toggle" onClick={play}>{playing ? <Pause size={18} aria-hidden /> : <Play size={18} aria-hidden />}{playing ? "Dừng" : "Phát"}</button>
        <button type="button" className="toggle" onClick={step}><StepForward size={18} aria-hidden />Từng nét</button>
        <button type="button" className="toggle" aria-pressed={slow} onClick={() => setSlow(!slow)}><Turtle size={18} aria-hidden />Chậm</button>
      </div>
      <p className="muted" role="status">{shown.animated ? `Nét ${shown.count}/${strokes.length}` : `${strokes.length} nét`}</p>
    </div>
  );
}

/** Chữ lớn có phát nét. Chưa có dữ liệu nét thì hiện chữ bằng phông. */
export function Glyph({ symbol }: { symbol: string }) {
  const { template } = useTemplates([...symbol].length === 1 ? [symbol] : []);
  const found = template(symbol);
  return found ? <StrokeOrder key={symbol} symbol={symbol} strokes={found.strokes} /> : <p lang="ja" className="big-glyph">{symbol}</p>;
}

/** Nhiều nét chồng lên nhau trong một ô, dùng ở màn kết quả. */
export function Drawing({ label, strokes, model, focus }: { label: string; strokes: Stroke[]; model?: Stroke[]; focus?: number | null }) {
  return (
    <svg viewBox={`0 0 ${size} ${size}`} className="drawing-box" role="img" aria-label={label}>
      <Grid />
      {model?.map((s, i) => <path key={i} className="ink ghost" d={path(s)} />)}
      {strokes.map((s, i) => <path key={i} className="ink" d={path(s)} data-focus={focus === i || undefined} />)}
    </svg>
  );
}

/** Chấm quá ngắn là lỡ chạm tay, không phải một nét. */
const minLength = 0.015;

interface CanvasProps {
  symbol: string; strokes: Stroke[]; onStroke: (s: Stroke) => void;
  /** Nét mờ để tô theo, và nét gợi ý kế tiếp. */
  ghost?: Stroke[]; hint?: Stroke | null; grid: boolean; disabled?: boolean;
}

/** Ô viết bằng ngón tay, bút hoặc chuột. Tọa độ nét nằm trong khung 0 đến 1. */
export function WritingCanvas({ symbol, strokes, onStroke, ghost, hint, grid, disabled }: CanvasProps) {
  const [current, setCurrent] = useState<Stroke>([]);
  const drawing = useRef<{ id: number; stroke: Stroke } | null>(null);
  const at = (box: DOMRect, e: { clientX: number; clientY: number }): Point => ({
    x: Math.min(1, Math.max(0, (e.clientX - box.left) / box.width)), y: Math.min(1, Math.max(0, (e.clientY - box.top) / box.height)),
  });
  const down = (e: PointerEvent<SVGSVGElement>) => {
    if (disabled || drawing.current || e.button !== 0) return;
    e.currentTarget.setPointerCapture(e.pointerId);
    drawing.current = { id: e.pointerId, stroke: [at(e.currentTarget.getBoundingClientRect(), e)] };
    setCurrent(drawing.current.stroke);
  };
  const move = (e: PointerEvent<SVGSVGElement>) => {
    const d = drawing.current;
    if (d?.id !== e.pointerId) return;
    const box = e.currentTarget.getBoundingClientRect(), events = e.nativeEvent.getCoalescedEvents?.() ?? [];
    d.stroke = [...d.stroke, ...(events.length ? events : [e.nativeEvent]).map((p) => at(box, p))];
    setCurrent(d.stroke);
  };
  const up = (e: PointerEvent<SVGSVGElement>) => {
    const d = drawing.current;
    if (d?.id !== e.pointerId) return;
    drawing.current = null;
    setCurrent([]);
    const [first] = d.stroke, far = Math.max(...d.stroke.map((p) => Math.hypot(p.x - first!.x, p.y - first!.y)));
    if (e.type === "pointerup" && far >= minLength) onStroke(d.stroke);
  };
  return (
    <svg viewBox={`0 0 ${size} ${size}`} className="writing" data-disabled={disabled || undefined} role="img" aria-label={`Ô viết chữ ${symbol}, đã viết ${strokes.length} nét`}
      onPointerDown={down} onPointerMove={move} onPointerUp={up} onPointerCancel={up}>
      {grid && <Grid />}
      {ghost && <>{ghost.map((s, i) => <path key={i} className="ink ghost" d={path(s)} />)}<Numbers strokes={ghost} /></>}
      {hint && <path className="ink hint-stroke" d={path(hint)} />}
      {[...strokes, current].map((s, i) => s.length > 0 && <path key={i} className="ink" d={path(s)} />)}
    </svg>
  );
}

/** Dữ liệu nét phát hành theo CC BY-SA nên phải ghi nguồn ở nơi hiện chữ. */
export const StrokeSource = () => <p className="muted">Nét chữ: <a href="https://kanjivg.tagaini.net" rel="noreferrer" target="_blank">KanjiVG</a> © Ulrich Apel, <a href="https://creativecommons.org/licenses/by-sa/3.0/deed.vi" rel="noreferrer" target="_blank">CC BY-SA 3.0</a>.</p>;
