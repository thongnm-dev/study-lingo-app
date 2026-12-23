import type { Point, Stroke } from "../../packages/stroke-core/src/index.ts";
import { scoreJa, SCORER_VERSION as JA_VERSION, type Issue, type Result } from "../../packages/stroke-ja/src/index.ts";
import { scoreZh, SCORER_VERSION as ZH_VERSION } from "../../packages/stroke-zh/src/index.ts";
import jaData from "../../packages/stroke-ja/data/trial.json";
import zhData from "../../packages/stroke-zh/data/trial.json";

type Lang = "ja" | "zh";
type Task = { char: string; goal: "dung" | "sai-thu-tu" };
interface Entry { lang: Lang; char: string; goal: Task["goal"]; strokes: number[][][]; accepted: boolean; issues: Issue[]; disputed: boolean; pointer: string }

const parse = (raw: { chars: Record<string, number[][][]> }) =>
  Object.fromEntries(Object.entries(raw.chars).map(([c, ss]) => [c, ss.map((s): Stroke => s.map(([x, y]) => ({ x: x!, y: y! })))]));
const data = { ja: parse(jaData), zh: parse(zhData) };
const chars = { ja: [..."あきさぬねわれはほるシツソナネ日本人山学"], zh: [..."你好我是叫名字学习人"] };
const swaps = { ja: [..."あきはネ日本学"], zh: [..."好我叫字学"] };
const rivals: Record<Lang, Record<string, string>> = {
  ja: { シ: "ツ", ツ: "シ", ソ: "ン", ね: "われ", れ: "わね", わ: "れね", ぬ: "め", さ: "ち" }, zh: { 人: "入八" },
};
const tasks = (l: Lang): Task[] => [...chars[l].map((char) => ({ char, goal: "dung" as const })), ...swaps[l].map((char) => ({ char, goal: "sai-thu-tu" as const }))];

const $ = <T extends HTMLElement>(id: string) => document.getElementById(id) as T;
const KEY = "langloop-stroke-lab-1";
const fresh = () => ({ writer: Math.random().toString(36).slice(2, 6).toUpperCase(), lang: "ja" as Lang, at: { ja: 0, zh: 0 }, entries: [] as Entry[], lag: [] as number[] });
let state = fresh();
try { state = { ...state, ...JSON.parse(localStorage.getItem(KEY) ?? "{}") }; } catch { /* không lưu được thì chạy trong bộ nhớ */ }
const save = () => { try { localStorage.setItem(KEY, JSON.stringify(state)); } catch { /* như trên */ } };

let strokes: Stroke[] = [], live: Stroke | null = null, pointer = "", result: Result | null = null, disputed = false;
const ink = $<HTMLCanvasElement>("ink"), grid = $<HTMLCanvasElement>("grid"), model = $<HTMLCanvasElement>("model");
const css = (name: string) => getComputedStyle($("app")).getPropertyValue(name).trim();

function fit(c: HTMLCanvasElement) {
  const size = c.clientWidth, ratio = Math.min(devicePixelRatio || 1, 3);
  if (c.width !== Math.round(size * ratio)) c.width = c.height = Math.round(size * ratio);
  const g = c.getContext("2d")!;
  g.setTransform(c.width, 0, 0, c.width, 0, 0);
  g.lineCap = g.lineJoin = "round";
  return g;
}
function path(g: CanvasRenderingContext2D, s: Stroke) {
  g.beginPath();
  g.moveTo(s[0]!.x, s[0]!.y);
  for (let i = 1; i < s.length - 1; i++) g.quadraticCurveTo(s[i]!.x, s[i]!.y, (s[i]!.x + s[i + 1]!.x) / 2, (s[i]!.y + s[i + 1]!.y) / 2);
  const last = s[s.length - 1]!;
  g.lineTo(last.x, last.y + (s.length === 1 ? 0.001 : 0));
  g.stroke();
}
function drawInk() {
  const g = fit(ink);
  g.clearRect(0, 0, 1, 1);
  const bad = new Set(result?.issues.flatMap((i) => ("written" in i ? (Array.isArray(i.written) ? i.written : [i.written]) : [])) ?? []);
  g.lineWidth = 0.028;
  strokes.forEach((s, i) => { g.strokeStyle = result ? css(bad.has(i) ? "--wa" : "--ok") : css("--tx"); path(g, s); });
  if (live) { g.strokeStyle = css("--tx"); path(g, live); }
}
function drawGrid() {
  const g = fit(grid);
  g.clearRect(0, 0, 1, 1); g.fillStyle = css("--soft"); g.fillRect(0, 0, 1, 1);
  g.strokeStyle = css("--pt"); g.globalAlpha = 0.45; g.lineWidth = 0.003; g.setLineDash([0.018, 0.014]); g.beginPath();
  g.moveTo(0.5, 0); g.lineTo(0.5, 1); g.moveTo(0, 0.5); g.lineTo(1, 0.5);
  if (state.lang === "zh") { g.moveTo(0, 0); g.lineTo(1, 1); g.moveTo(1, 0); g.lineTo(0, 1); }
  g.stroke(); g.setLineDash([]); g.globalAlpha = 1;
}
function drawModel(t: Stroke[]) {
  const g = fit(model);
  g.clearRect(0, 0, 1, 1); g.strokeStyle = css("--tx"); g.lineWidth = 0.045;
  t.forEach((s) => path(g, s));
  g.textAlign = "center"; g.textBaseline = "middle";
  const px = model.width;
  g.setTransform(1, 0, 0, 1, 0, 0);
  t.forEach((s, i) => {
    const a = s[0]!, b = s[Math.min(3, s.length - 1)]!, d = Math.hypot(b.x - a.x, b.y - a.y) || 1;
    const x = Math.min(0.93, Math.max(0.07, a.x - ((b.x - a.x) / d) * 0.07)) * px, y = Math.min(0.93, Math.max(0.07, a.y - ((b.y - a.y) / d) * 0.07)) * px;
    g.fillStyle = css("--p"); g.beginPath(); g.arc(x, y, px * 0.06, 0, 7); g.fill();
    g.fillStyle = css("--on"); g.font = `700 ${px * 0.09}px sans-serif`; g.fillText(String(i + 1), x, y + px * 0.005);
  });
}

const say = (i: Issue): string => {
  switch (i.kind) {
    case "thieu-net": return `Còn thiếu nét ${i.template.map((n) => n + 1).join(", ")}.`;
    case "thua-net": return `Thừa ${i.written.length} nét.`;
    case "sai-thu-tu": return `Nét bạn viết thứ ${i.written + 1} đúng ra là nét ${i.template + 1}.`;
    case "sai-huong": return `Nét ${i.template + 1} viết ngược hướng.`;
    case "chua-giong": return `Nét ${i.template + 1} chưa giống mẫu.`;
    case "giong-chu-khac": return `Trông giống chữ ${i.char} hơn.`;
    case "lech-vi-tri": return `Nét ${i.template + 1} hơi lệch chỗ.`;
  }
};
const quantile = (v: number[], q: number) => [...v].sort((a, b) => a - b)[Math.min(v.length - 1, Math.floor(v.length * q))] ?? 0;
const share = (a: number, b: number) => (b ? `${a}/${b} (${Math.round((100 * a) / b)}%)` : "chưa có");

function render() {
  const l = state.lang, all = tasks(l), task = all[state.at[l]];
  $("app").dataset.lang = l;
  $("ja").setAttribute("aria-pressed", String(l === "ja")); $("zh").setAttribute("aria-pressed", String(l === "zh"));
  $("bar").style.width = `${(100 * state.at[l]) / all.length}%`;
  $("count").textContent = `${Math.min(state.at[l] + 1, all.length)}/${all.length}`;
  const wrongRound = task?.goal === "sai-thu-tu";
  $("step").textContent = !task ? "Đã viết hết" : wrongRound ? "Vòng 2: cố ý viết sai thứ tự" : "Vòng 1: viết đúng";
  $("task").textContent = !task ? "Cảm ơn bạn!" : wrongRound ? "Đổi thứ tự hai nét bất kỳ" : "Viết chữ này";
  $("hint").textContent = !task ? "Đổi sang ngôn ngữ kia, hoặc chép kết quả ở dưới." : wrongRound ? "Hình dạng vẫn như mẫu, chỉ đổi thứ tự viết." : "Viết theo số thứ tự nét, bằng tốc độ bình thường của bạn.";
  model.style.visibility = task ? "visible" : "hidden";
  if (task) drawModel(data[l][task.char]!);
  drawGrid(); drawInk();
  const v = $("verdict");
  v.className = "verdict" + (result ? (result.accepted ? " good" : " fix") : "");
  v.replaceChildren();
  const head = document.createElement("strong");
  head.textContent = !result ? "Viết xong thì bấm Chấm." : result.accepted ? "Đạt" : "Cần xem lại";
  v.append(head);
  if (result?.issues.length) { const ul = document.createElement("ul"); for (const i of result.issues) { const li = document.createElement("li"); li.textContent = say(i); ul.append(li); } v.append(ul); }
  $<HTMLButtonElement>("check").disabled = !strokes.length || !!result;
  $<HTMLButtonElement>("undo").disabled = !strokes.length || !!result;
  $<HTMLButtonElement>("clear").disabled = !strokes.length;
  $<HTMLButtonElement>("next").disabled = $<HTMLButtonElement>("wrong").disabled = !result;
  $("wrong").setAttribute("aria-pressed", String(disputed));
  const ok = state.entries.filter((e) => e.goal === "dung"), bad = state.entries.filter((e) => e.goal === "sai-thu-tu");
  const rows: [string, string][] = [
    ["Mã người viết", state.writer],
    ["Chữ viết đúng được chấp nhận", share(ok.filter((e) => e.accepted).length, ok.length)],
    ["Lỗi thứ tự được phát hiện", share(bad.filter((e) => e.issues.some((i) => i.kind === "sai-thu-tu")).length, bad.length)],
    ["Bạn báo máy chấm sai", String(state.entries.filter((e) => e.disputed).length)],
    ["Độ trễ, giữa và 95%", state.lag.length ? `${quantile(state.lag, 0.5).toFixed(0)}ms và ${quantile(state.lag, 0.95).toFixed(0)}ms` : "chưa có"],
  ];
  $("stats").replaceChildren(...rows.flatMap(([a, b]) => { const dt = document.createElement("dt"), dd = document.createElement("dd"); dt.textContent = a; dd.textContent = b; return [dt, dd]; }));
}

const at = (e: PointerEvent): Point => { const r = ink.getBoundingClientRect(); return { x: (e.clientX - r.left) / r.width, y: (e.clientY - r.top) / r.height, t: e.timeStamp }; };
let queued = 0;
function paint(stamp: number) {
  if (queued) return;
  queued = stamp;
  requestAnimationFrame(() => {
    drawInk();
    const lag = performance.now() - queued;
    queued = 0;
    if (lag >= 0 && lag < 1000) { state.lag.push(Math.round(lag * 10) / 10); if (state.lag.length > 4000) state.lag.splice(0, 1000); }
  });
}
ink.addEventListener("pointerdown", (e) => {
  if (live || result || e.button !== 0 || !tasks(state.lang)[state.at[state.lang]]) return;
  e.preventDefault();
  try { ink.setPointerCapture(e.pointerId); } catch { /* con trỏ giả lập */ }
  pointer = e.pointerType; live = [at(e)]; paint(e.timeStamp);
});
ink.addEventListener("pointermove", (e) => {
  if (!live) return;
  const batch = e.getCoalescedEvents?.() ?? [];
  for (const p of batch.length ? batch : [e]) live.push(at(p));
  paint(e.timeStamp);
});
const end = () => { if (!live) return; strokes.push(live); live = null; render(); };
ink.addEventListener("pointerup", end); ink.addEventListener("pointercancel", end);

$("undo").onclick = () => { strokes.pop(); render(); };
$("clear").onclick = () => { strokes = []; result = null; disputed = false; render(); };
$("check").onclick = () => {
  const l = state.lang, { char } = tasks(l)[state.at[l]]!, t = data[l][char]!;
  const near = Object.fromEntries([...(rivals[l][char] ?? "")].map((c) => [c, data[l][c]!]));
  result = l === "ja" ? scoreJa(char, strokes, t, near) : scoreZh(strokes, t, near);
  render(); $("next").focus();
};
$("wrong").onclick = () => { disputed = !disputed; render(); };
$("next").onclick = () => {
  const l = state.lang, task = tasks(l)[state.at[l]]!;
  const slim = strokes.map((s) => s.map((p) => [+p.x.toFixed(3), +p.y.toFixed(3), Math.round(p.t! - strokes[0]![0]!.t!)]));
  state.entries.push({ lang: l, ...task, strokes: slim, accepted: result!.accepted, issues: result!.issues, disputed, pointer });
  state.at[l]++; strokes = []; result = null; disputed = false; save(); render();
};
for (const l of ["ja", "zh"] as const) $(l).onclick = () => { state.lang = l; strokes = []; result = null; disputed = false; save(); render(); };
$("copy").onclick = async () => {
  const out = $<HTMLTextAreaElement>("out");
  out.value = JSON.stringify({ v: 1, writer: state.writer, scorer: [JA_VERSION, ZH_VERSION], screen: [innerWidth, innerHeight, devicePixelRatio], lag: [quantile(state.lag, 0.5), quantile(state.lag, 0.95), state.lag.length], entries: state.entries });
  let done = false;
  try { await navigator.clipboard.writeText(out.value); done = true; } catch { /* trình duyệt chặn */ }
  if (!done) { out.hidden = false; out.select(); try { done = document.execCommand("copy"); } catch { /* như trên */ } }
  $("copy").textContent = done ? "Đã chép" : "Chọn và chép ở ô dưới";
  setTimeout(() => { $("copy").textContent = "Chép kết quả"; }, 2500);
};
let armed = false;
$("reset").onclick = () => {
  if (!armed) { armed = true; $("reset").textContent = "Bấm lần nữa để xóa"; setTimeout(() => { armed = false; $("reset").textContent = "Xóa, đổi người viết"; }, 3000); return; }
  armed = false; $("reset").textContent = "Xóa, đổi người viết"; state = { ...fresh(), lang: state.lang }; strokes = []; result = null; disputed = false; save(); render();
};
new ResizeObserver(render).observe(ink);
matchMedia("(prefers-color-scheme: dark)").addEventListener("change", render);
new MutationObserver(render).observe(document.documentElement, { attributes: true, attributeFilter: ["data-theme"] });
render();
