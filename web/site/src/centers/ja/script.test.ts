import { describe, expect, it } from "vitest";
import type { Stroke } from "@langloop/stroke-core";
import type { Result } from "@langloop/stroke-ja";
import { dueText, feedback, learned, nextRow, rows, sameSound } from "./script";
import type { KanaEntry } from "./study";

const card = { dueAt: "", strength: 1 };
const kana = (symbol: string, row: string, column: string, more: Partial<KanaEntry> = {}): KanaEntry => ({
  id: symbol, script: "hiragana", symbol, romaji: row, group: "basic", row, column, mnemonicVi: "", audio: "", cards: { read: null, write: null }, words: [], ...more,
});
const chart = [kana("あ", "a", "a", { cards: { read: card, write: card } }), kana("い", "a", "i", { cards: { read: card, write: card } }), kana("か", "ka", "a", { cards: { read: card, write: null } }), kana("き", "ka", "i")];

describe("bảng chữ", () => {
  it("gom hàng và chọn hàng nên luyện", () => {
    expect(rows(chart).map((r) => r.cells.length)).toEqual([2, 2]);
    expect(nextRow(chart)?.key).toBe("ka");
    expect(nextRow(chart.slice(0, 2))?.key).toBe("a");
    expect(nextRow([kana("きゃ", "kya", "a")])).toBeUndefined();
    expect(learned(chart)).toBe(3);
  });
  it("tìm chữ cùng âm ở bảng kia", () => {
    const ka = kana("カ", "ka", "a", { script: "katakana" });
    expect(sameSound(ka, [...chart, ka])?.symbol).toBe("か");
    expect(sameSound({ ...ka, group: "loanword" }, chart)).toBeUndefined();
  });
  it("chỉ kể hệ chữ có chữ tới hạn", () => {
    expect(dueText({ total: 3, counts: { hiragana: 2, katakana: 0, kanji: 1 }, nextAt: null, cards: [] })).toBe("2 Hiragana, 1 Kanji");
  });
});

describe("lời nhận xét", () => {
  const strokes = (n: number): Stroke[] => Array.from({ length: n }, () => [{ x: 0, y: 0 }, { x: 1, y: 1 }]);
  const result = (issues: Result["issues"], level: Result["shapes"][number]["level"] = "tot"): Result => ({ accepted: issues.length === 0, issues, shapes: [{ template: 0, level }], scorerVersion: "" });
  const text = (r: Result, written: number) => feedback(r, strokes(written), strokes(3)).criteria.map((c) => c.text);
  it("đủ bốn tiêu chí khi viết đúng", () => {
    expect(text(result([], "kha"), 3)).toEqual(["3/3", "Đúng", "Đúng", "Khá giống"]);
    expect(feedback(result([]), strokes(3), strokes(3))).toMatchObject({ advice: "", stroke: null });
  });
  it("chỉ đúng nét sai", () => {
    expect(text(result([{ kind: "thieu-net", template: [2] }]), 2)[0]).toBe("2/3, thiếu nét 3");
    expect(text(result([{ kind: "sai-thu-tu", written: 0, template: 1 }, { kind: "sai-thu-tu", written: 1, template: 0 }]), 3)[1]).toBe("Nét 1, 2 chưa đúng lượt");
    const back = feedback(result([{ kind: "sai-huong", written: 1, template: 1 }]), strokes(3), strokes(3));
    expect(back.criteria[2]).toEqual({ name: "Hướng nét", ok: false, text: "Nét 2 ngược hướng" });
    expect(back.stroke).toBe(1);
    expect(text(result([{ kind: "giong-chu-khac", char: "ツ" }]), 3)[3]).toBe("Giống chữ ツ hơn");
  });
  it("lệch vị trí vẫn đạt", () => {
    expect(feedback(result([{ kind: "lech-vi-tri", written: 0, template: 0 }]), strokes(3), strokes(3)).criteria.every((c) => c.ok)).toBe(true);
  });
});
