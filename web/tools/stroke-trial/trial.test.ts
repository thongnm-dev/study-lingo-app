import { expect, it } from "vitest";
import { crossSource, trial } from "./run.ts";

/** Chặn việc sửa bộ chấm làm tụt kết quả. Người viết giả lập, nên đây là mức sàn để so sánh chứ không phải chất lượng thật. */
it("giữ ngưỡng đã chốt: 95% chữ đúng được chấp nhận, 90% lỗi thứ tự được phát hiện", () => {
  const r = trial(7, 12, 2);
  const rate = (k: string) => r[k]!.ok / r[k]!.n;
  for (const l of ["ja", "zh"]) {
    expect(rate(`${l} viết đúng`)).toBeGreaterThanOrEqual(0.95);
    expect(rate(`${l} sai thứ tự`)).toBeGreaterThanOrEqual(0.9);
    expect(rate(`${l} ngược hướng`)).toBeGreaterThanOrEqual(0.9);
    expect(rate(`${l} viết nhầm chữ giống`)).toBeGreaterThanOrEqual(0.9);
  }
});
it("chấp nhận cùng một chữ vẽ từ nguồn khác", () => {
  expect(crossSource().every((x) => x.ja.accepted && x.zh.accepted)).toBe(true);
});
