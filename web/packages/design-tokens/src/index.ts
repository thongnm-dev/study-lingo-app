/** Token của design system. Nguồn: docs/04-ui-ux/design-system.md. Sửa ở đó trước rồi mới sửa ở đây. */
export type Theme = "light" | "dark";
export type Brand = "common" | "en" | "ja" | "zh";

export const neutral = {
  light: { bg: "#FAF8F5", surface: "#FFFFFF", text: "#1F2430", muted: "#5B6272", border: "#E4E0DA", control: "#7E8595",
    success: "#14683D", successBg: "#E6F6EC", danger: "#A3170F", dangerBg: "#FDECEA", warning: "#6B4E00", warningBg: "#FFF8D6", info: "#0B5A6E", infoBg: "#E3F5F9" },
  dark: { bg: "#14171F", surface: "#1E2330", text: "#F2F4F8", muted: "#AEB5C4", border: "#333A4A", control: "#7E8595",
    success: "#7FE0A7", successBg: "#173324", danger: "#FFB3AC", dangerBg: "#3D1D1B", warning: "#FFE08A", warningBg: "#362D10", info: "#8FDDF0", infoBg: "#14313A" },
} as const satisfies Record<Theme, Record<string, string>>;

interface BrandColors { primary: string; onPrimary: string; soft: string; text: string }
export const brand: Record<Theme, Record<Brand, BrandColors>> = {
  light: {
    common: { primary: "#5B45C9", onPrimary: "#FFFFFF", soft: "#EFECFB", text: "#43319E" },
    en: { primary: "#1D5FD1", onPrimary: "#FFFFFF", soft: "#E8F0FE", text: "#174CA8" },
    ja: { primary: "#C2315F", onPrimary: "#FFFFFF", soft: "#FDEBF1", text: "#9C2149" },
    zh: { primary: "#F5A524", onPrimary: "#1F2430", soft: "#FFF3DC", text: "#8A4B00" },
  },
  dark: {
    common: { primary: "#B7A8FF", onPrimary: "#1F2430", soft: "#2A2650", text: "#B7A8FF" },
    en: { primary: "#8AB4FF", onPrimary: "#1F2430", soft: "#1A2B4D", text: "#8AB4FF" },
    ja: { primary: "#FF9DBB", onPrimary: "#1F2430", soft: "#421F30", text: "#FF9DBB" },
    zh: { primary: "#FFC666", onPrimary: "#1F2430", soft: "#3D2F16", text: "#FFC666" },
  },
};

export const space = [0, 4, 8, 12, 16, 24, 32, 48, 64] as const;
export const radius = { input: 8, button: 12, card: 20, dialog: 28 } as const;
export const breakpoint = { tablet: 600, web: 1024 } as const;
export const touchTarget = 44;

const kebab = (s: string) => s.replace(/[A-Z]/g, (c) => `-${c.toLowerCase()}`);
const vars = (o: object, prefix = "") => Object.entries(o).map(([k, v]) => `--${prefix}${kebab(k)}:${v};`).join("");

/**
 * CSS cho Web: biến trung tính ở :root, biến --brand-* theo data-center. Tiền tố giữ cho --brand-text không đè lên --text.
 * data-theme trên thẻ html là lựa chọn của người dùng. Không có thì theo thiết bị.
 */
export function toCss(): string {
  // Mảng màu lớn ở đầu trang: nền sáng dùng màu trung tâm, nền tối dùng màu trầm để không chói.
  const colors = (t: Theme, b: Brand) => {
    const c = brand[t][b];
    return vars({ ...c, hero: t === "light" ? c.primary : c.soft, onHero: t === "light" ? c.onPrimary : neutral.dark.text }, "brand-");
  };
  const block = (t: Theme, root: string) =>
    `${root}{color-scheme:${t};${vars(neutral[t])}${colors(t, "common")}}` +
    (["en", "ja", "zh"] as const).map((b) => `${root} [data-center=${b}]{${colors(t, b)}}`).join("");
  return block("light", ":root") + `@media (prefers-color-scheme:dark){${block("dark", ":root:not([data-theme=light])")}}` + block("dark", ":root[data-theme=dark]");
}
