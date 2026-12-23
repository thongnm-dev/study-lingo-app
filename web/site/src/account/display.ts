import type { Settings } from "./api";

const key = "langloop.display";

/** Gắn cài đặt hiển thị lên thẻ html. globals.css và token đọc các thuộc tính này. */
export function applyDisplay(settings: Settings) {
  const data = document.documentElement.dataset;
  if (settings.theme === "system") delete data.theme; else data.theme = settings.theme;
  data.text = settings.textSize;
  data.motion = settings.reduceMotion ? "reduce" : "full";
  try { localStorage.setItem(key, JSON.stringify({ theme: data.theme, text: data.text, motion: data.motion })); } catch { /* trình duyệt chặn lưu trữ: lần sau trang chỉ nháy màu một chút */ }
}

/** Chạy trước khi vẽ trang, để người chọn nền tối không thấy trang nháy sáng. */
export const displayScript =
  `try{const s=JSON.parse(localStorage.getItem("${key}")||"{}");for(const k in s)document.documentElement.dataset[k]=s[k]}catch{}`;
