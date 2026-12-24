import { describe, expect, it } from "vitest";
import { menu as en } from "./en/menu";
import { menu as ja } from "./ja/menu";
import { menu as zh } from "./zh/menu";

describe.each([en, ja, zh])("menu $lang", (menu) => {
  const slugs = menu.sections.map((s) => s.slug);
  it("không trùng đường dẫn", () => expect(new Set(slugs).size).toBe(slugs.length));
  it("thanh dưới có ba mục đều nằm trong menu", () => {
    expect(menu.tabs).toHaveLength(3);
    for (const t of menu.tabs) expect(slugs).toContain(t.slug);
  });
  it("mọi mục có lời giới thiệu, trừ trang chủ", () => { for (const s of menu.sections) expect(s.about === "").toBe(s.slug === ""); });
});

it("mục thứ ba của thanh dưới là điểm riêng của mỗi ngôn ngữ", () =>
  expect([en, ja, zh].map((m) => m.tabs[2]!.label)).toEqual(["Kỹ năng", "Chữ viết", "Âm & Chữ"]));
