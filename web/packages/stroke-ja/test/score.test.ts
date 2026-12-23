import { readFileSync } from "node:fs";
import { describe, expect, it } from "vitest";
import type { Stroke } from "@langloop/stroke-core";
import { scoreJa } from "../src/index.ts";

const raw = JSON.parse(readFileSync(new URL("../data/trial.json", import.meta.url), "utf8")) as { chars: Record<string, [number, number][][]> };
const data = Object.fromEntries(Object.entries(raw.chars).map(([c, ss]) => [c, ss.map((s): Stroke => s.map(([x, y]) => ({ x, y })))]));
const score = (c: string, w: Stroke[], rivals: string[] = []) => scoreJa(c, w, data[c]!, Object.fromEntries(rivals.map((r) => [r, data[r]!])));
const kinds = (r: ReturnType<typeof score>) => r.issues.map((i) => i.kind);

describe("chấm tiếng Nhật", () => {
  it.each(Object.keys(data))("chấp nhận chữ mẫu %s", (c) => expect(score(c, data[c]!)).toMatchObject({ accepted: true, issues: [] }));
  it("chỉ ra đúng hai nét bị đổi thứ tự", () => {
    const [a, b, ...rest] = data["あ"]!;
    expect(score("あ", [b!, a!, ...rest]).issues).toEqual([
      { kind: "sai-thu-tu", written: 0, template: 1 }, { kind: "sai-thu-tu", written: 1, template: 0 },
    ]);
  });
  it("chỉ ra nét viết ngược hướng", () => {
    const w = data["あ"]!.map((s, i) => (i === 1 ? [...s].reverse() : s));
    expect(score("あ", w).issues).toEqual([{ kind: "sai-huong", written: 1, template: 1 }]);
  });
  it("chỉ ra nét còn thiếu và nét thừa", () => {
    const w = data["あ"]!;
    expect(score("あ", w.slice(0, -1)).issues).toEqual([{ kind: "thieu-net", template: [w.length - 1] }]);
    expect(kinds(score("あ", [...w, [{ x: 0.1, y: 0.9 }, { x: 0.3, y: 0.95 }]]))).toContain("thua-net");
  });
  it("nhận ra chữ dễ nhầm", () => {
    for (const [a, b] of [["未", "末"], ["ね", "れ"], ["シ", "ツ"]] as [string, string][]) {
      expect(kinds(score(a, data[b]!, [b]))).toContain("giong-chu-khac");
      expect(score(a, data[a]!, [b]).accepted).toBe(true);
    }
  });
});
