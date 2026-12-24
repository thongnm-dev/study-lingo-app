import { describe as group, expect, it } from "vitest";
import { describe, interval, plain, when } from "./schedule";

group("lịch ôn", () => {
  const now = new Date(2026, 11, 24, 21, 0);
  const at = (days: number, hour: number) => new Date(2026, 11, 24 + days, hour).toISOString();
  it.each([[-3, 9, "hôm nay"], [0, 23, "hôm nay"], [1, 1, "ngày mai"], [2, 0, "sau 2 ngày"], [60, 9, "sau 2 tháng"]])("hẹn %i ngày lúc %i giờ là %s", (days, hour, text) =>
    expect(when(at(days, hour), now)).toBe(text));
  it("rút gọn khoảng dài", () => expect([1, 29, 45, 365, 550].map(interval)).toEqual(["1 ngày", "29 ngày", "2 tháng", "1 năm", "1,5 năm"]));
  it("mục chưa vào lịch", () => expect(describe(null)).toBe("Chưa học"));
  it("tìm không cần dấu", () => expect(plain(" Đại học xué ")).toBe("dai hoc xue"));
});
