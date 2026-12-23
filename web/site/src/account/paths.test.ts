import { describe, expect, it } from "vitest";
import { landing, maskEmail, safeNext } from "./paths";

describe("safeNext", () => {
  it("giữ đường dẫn trong LangLoop", () => expect(safeNext("/ja/kanji?x=1#a")).toBe("/ja/kanji?x=1#a"));
  it.each([null, "", "ja", "https://xau.example", "//xau.example", "/\\xau.example", "/\t/xau.example", "javascript:alert(1)"])("bỏ %j", (next) => expect(safeNext(next)).toBeNull());
});

describe("landing", () => {
  it("mở lại trang đang dở", () => expect(landing("/zh/tones", 0)).toBe("/zh/tones"));
  it("chưa có ngôn ngữ thì chọn trước", () => expect(landing(null, 0)).toBe("/languages/add"));
  it("có ngôn ngữ thì về Tổng quan", () => expect(landing("//xau.example", 2)).toBe("/home"));
});

it("che email", () => {
  expect(maskEmail("minh@mail.com")).toBe("m***@mail.com");
  expect(maskEmail("a@b.vn")).toBe("a***@b.vn");
});
