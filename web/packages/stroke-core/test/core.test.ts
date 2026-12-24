import { describe, expect, it } from "vitest";
import { assign, length, measure, resample, type Stroke } from "../src/index.ts";

const line = (x0: number, y0: number, x1: number, y1: number): Stroke =>
  Array.from({ length: 10 }, (_, i) => ({ x: x0 + ((x1 - x0) * i) / 9, y: y0 + ((y1 - y0) * i) / 9 }));
const ten = [line(0.1, 0.4, 0.9, 0.4), line(0.5, 0.1, 0.5, 0.9)];

describe("hình học", () => {
  it("lấy mẫu đều và giữ hai đầu nét", () => {
    const s = resample([{ x: 0, y: 0 }, { x: 0.1, y: 0 }, { x: 1, y: 0 }], 11);
    expect(s).toHaveLength(11);
    s.forEach((p, i) => expect(p.x).toBeCloseTo(i / 10));
    expect(length(s)).toBeCloseTo(1);
  });
  it("lấy mẫu được nét chỉ có một điểm lặp lại", () => {
    expect(resample([{ x: 1, y: 1 }, { x: 1, y: 1 }], 4)).toHaveLength(4);
  });
  it("ghép cặp cho tổng chi phí nhỏ nhất, kể cả khi thừa cột", () => {
    expect(assign([[4, 1, 3], [2, 0, 5], [3, 2, 2]])).toEqual([1, 0, 2]);
    expect(assign([[9, 9, 1], [1, 9, 1]])).toEqual([2, 0]);
  });
});

describe("đo chữ viết", () => {
  it("chữ trùng mẫu thì mọi độ lệch bằng 0", () => {
    const m = measure(ten, ten);
    expect(m.fit).toBeCloseTo(0);
    expect(m.strokes.every((s) => s.shape < 1e-9 && s.written === s.template)).toBe(true);
  });
  it("không phụ thuộc cỡ chữ và chỗ viết", () => {
    const small = ten.map((s) => s.map((p) => ({ x: p.x * 0.4 + 0.5, y: p.y * 0.4 + 0.1 })));
    expect(measure(small, ten).fit).toBeCloseTo(0);
  });
  it("bỏ qua chạm nhầm", () => {
    expect(measure([...ten, [{ x: 0.2, y: 0.2 }, { x: 0.201, y: 0.2 }]], ten).writtenCount).toBe(2);
  });
  it("chưa viết gì thì báo thiếu mọi nét", () => {
    expect(measure([], ten).missing).toEqual([0, 1]);
  });
});
