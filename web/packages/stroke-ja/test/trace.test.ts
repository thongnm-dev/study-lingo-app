import { readFileSync } from "node:fs";
import { describe, expect, it } from "vitest";
import type { Stroke } from "@langloop/stroke-core";
import { traceJa } from "../src/index.ts";

const raw = JSON.parse(readFileSync(new URL("../data/trial.json", import.meta.url), "utf8")) as { chars: Record<string, [number, number][][]> };
const data = Object.fromEntries(Object.entries(raw.chars).map(([c, ss]) => [c, ss.map((s): Stroke => s.map(([x, y]) => ({ x, y })))]));

describe("tô theo nét mờ", () => {
  it.each(Object.keys(data))("chấp nhận mọi nét mẫu của %s", (c) => {
    data[c]!.forEach((s, i) => expect(traceJa(s, data[c]!, i)).toEqual({ kind: "dung" }));
  });
  it("báo ngay nét sai thứ tự, ngược hướng và nét chưa sát", () => {
    const t = data["あ"]!;
    expect(traceJa(t[2]!, t, 0)).toEqual({ kind: "sai-thu-tu", template: 2 });
    expect(traceJa([...t[0]!].reverse(), t, 0)).toEqual({ kind: "sai-huong" });
    expect(traceJa(data["ノ"]![0]!.map((p) => ({ x: p.x, y: p.y + 0.4 })), data["ノ"]!, 0)).toEqual({ kind: "chua-sat" });
  });
});
