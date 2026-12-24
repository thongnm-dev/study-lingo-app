import type { Stroke } from "@langloop/stroke-core";
import type { Issue, Result } from "@langloop/stroke-ja";
import type { KanaEntry, Script, ScriptDue } from "./study";

export const scriptNames: Record<Script | "kanji", string> = { hiragana: "Hiragana", katakana: "Katakana", kanji: "Kanji" };
export const columns = ["a", "i", "u", "e", "o"] as const;

export const charHref = (script: Script | "kanji", symbol: string) => `/ja/${script}/${encodeURIComponent(symbol)}`;
export const practiceHref = (script: Script | "kanji", symbols: string[]) => `/ja/${script}/practice?chars=${encodeURIComponent(symbols.join(""))}`;

/** Âm ghép như きゃ gồm hai chữ học viết riêng. */
export const writable = (symbol: string) => [...symbol].length === 1;

export interface Row { key: string; cells: KanaEntry[] }
/** Gom các chữ thành hàng, giữ thứ tự bảng. */
export function rows(list: KanaEntry[]): Row[] {
  const out: Row[] = [];
  for (const k of list) {
    if (out.at(-1)?.key !== k.row) out.push({ key: k.row, cells: [] });
    out.at(-1)!.cells.push(k);
  }
  return out;
}

export const learned = (list: { cards: KanaEntry["cards"] }[]) => list.filter((k) => k.cards.read).length;

/** Hàng nên luyện: hàng đầu tiên còn chữ chưa viết lần nào, viết hết rồi thì quay lại hàng đầu. */
export function nextRow(list: KanaEntry[]): Row | undefined {
  const all = rows(list.filter((k) => writable(k.symbol)));
  return all.find((r) => r.cells.some((k) => !k.cards.write)) ?? all[0];
}

/** Chữ Hiragana cùng âm với một chữ Katakana. Âm cho từ mượn thì không có. */
export const sameSound = (k: KanaEntry, all: KanaEntry[]) =>
  all.find((o) => o.script !== k.script && o.group === k.group && o.row === k.row && o.column === k.column);

export const dueText = ({ counts }: ScriptDue) =>
  (["hiragana", "katakana", "kanji"] as const).filter((s) => counts[s] > 0).map((s) => `${counts[s]} ${scriptNames[s]}`).join(", ");

const numbers = (list: number[]) => list.map((i) => i + 1).join(", ");
const shapes = { tot: "Giống mẫu", kha: "Khá giống", "chua-giong": "Chưa giống mẫu" };

export interface Criterion { name: string; text: string; ok: boolean }
/** Bốn tiêu chí của màn kết quả và một lời khuyên. stroke là nét mẫu nên xem lại. */
export interface Feedback { criteria: Criterion[]; advice: string; stroke: number | null }

/** Đổi kết quả chấm thành lời cho người học. Lệch vị trí chỉ là lời khuyên, không trừ điểm. */
export function feedback({ issues, shapes: levels }: Result, written: Stroke[], template: Stroke[]): Feedback {
  const pick = <K extends Issue["kind"]>(kind: K) => issues.filter((i): i is Extract<Issue, { kind: K }> => i.kind === kind);
  const order = pick("sai-thu-tu").map((i) => i.template).sort((a, b) => a - b), back = pick("sai-huong").map((i) => i.template);
  const shape = pick("chua-giong").map((i) => i.template), off = pick("lech-vi-tri").map((i) => i.template);
  const missing = pick("thieu-net").flatMap((i) => i.template), extra = pick("thua-net").flatMap((i) => i.written);
  // Viết sai thứ tự thì chữ dễ nhầm có thể khớp hơn dù hình vẫn đúng, nên chưa nhắc chữ đó.
  const other = order.length ? undefined : pick("giong-chu-khac")[0]?.char;
  const count = written.length === template.length;
  const worst = levels.some((s) => s.level === "chua-giong") ? "chua-giong" : levels.some((s) => s.level === "kha") ? "kha" : "tot";
  const criteria = [
    { name: "Số nét", ok: count, text: `${written.length}/${template.length}${count ? "" : missing.length ? `, thiếu nét ${numbers(missing)}` : `, thừa ${extra.length} nét`}` },
    { name: "Thứ tự", ok: order.length === 0, text: order.length ? `Nét ${numbers(order)} chưa đúng lượt` : "Đúng" },
    { name: "Hướng nét", ok: back.length === 0, text: back.length ? `Nét ${numbers(back)} ngược hướng` : "Đúng" },
    { name: "Hình dạng", ok: shape.length === 0 && !other, text: other ? `Giống chữ ${other} hơn` : shape.length ? `Nét ${numbers(shape)} chưa giống` : shapes[worst] },
  ];
  const [stroke = null] = [...missing, ...order, ...back, ...shape, ...off];
  const advice = missing.length ? `Xem lại nét ${missing[0]! + 1}, rồi viết đủ ${template.length} nét.`
    : extra.length ? `Chữ này chỉ có ${template.length} nét. Nhấc bút ít hơn nhé.`
    : order.length ? "Viết các nét theo số thứ tự trên chữ mẫu."
    : back.length ? `Nét ${back[0]! + 1} bắt đầu từ đầu có đánh số.`
    : other ? `Đặt cạnh chữ ${other} để thấy chỗ khác nhau.`
    : shape.length ? `Nhìn độ cong và độ dài của nét ${shape[0]! + 1} trên chữ mẫu.`
    : off.length ? `Nét ${off[0]! + 1} đặt hơi lệch. Chữ vẫn đạt.` : "";
  return { criteria, advice, stroke };
}
