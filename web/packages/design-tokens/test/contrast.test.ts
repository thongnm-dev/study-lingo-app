import { describe, expect, it } from "vitest";
import { brand, neutral, toCss, type Brand, type Theme } from "../src/index.ts";

const lum = (hex: string) => {
  const [r, g, b] = [1, 3, 5].map((i) => parseInt(hex.slice(i, i + 2), 16) / 255).map((c) => (c <= 0.04045 ? c / 12.92 : ((c + 0.055) / 1.055) ** 2.4));
  return 0.2126 * r! + 0.7152 * g! + 0.0722 * b!;
};
const ratio = (a: string, b: string) => { const [x, y] = [lum(a), lum(b)].sort((p, q) => q - p); return (x! + 0.05) / (y! + 0.05); };

describe.each(["light", "dark"] as Theme[])("tương phản chữ, nền %s", (t) => {
  const n = neutral[t];
  it.each([["text", "bg"], ["text", "surface"], ["muted", "bg"], ["muted", "surface"], ["success", "successBg"], ["danger", "dangerBg"], ["warning", "warningBg"], ["info", "infoBg"]] as const)(
    "%s trên %s đạt 4.5", (a, b) => expect(ratio(n[a], n[b])).toBeGreaterThanOrEqual(4.5));
  it.each(["common", "en", "ja", "zh"] as Brand[])("màu %s đạt 4.5", (b) => {
    const c = brand[t][b];
    for (const [x, y] of [[c.onPrimary, c.primary], [c.text, c.soft], [c.text, n.surface], [n.text, c.soft]] as const) expect(ratio(x, y)).toBeGreaterThanOrEqual(4.5);
  });
});

describe("toCss", () => {
  const css = toCss();
  it("lựa chọn sáng thắng cài đặt tối của thiết bị", () => expect(css).toContain("(prefers-color-scheme:dark){:root:not([data-theme=light]){"));
  it("chữ chính giữ màu trung tính", () => expect(css.match(/--text:#1F2430/g)).toHaveLength(1));
  it("lựa chọn tối đổi cả màu trung tâm", () => expect(css).toContain(`:root[data-theme=dark] [data-center=ja]{--brand-primary:${brand.dark.ja.primary}`));
});
