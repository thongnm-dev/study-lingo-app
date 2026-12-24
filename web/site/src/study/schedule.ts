import type { ReviewState } from "./types";

const day = 86_400_000;
const midnight = (at: Date) => new Date(at.getFullYear(), at.getMonth(), at.getDate()).getTime();

/** Số ngày từ hôm nay tới lúc hẹn, theo lịch chứ không theo giờ. Quá hạn cũng là 0. */
export const daysUntil = (iso: string, now = new Date()) => Math.max(0, Math.round((midnight(new Date(iso)) - midnight(now)) / day));

/** Khoảng cách ngắn gọn cho nút đánh giá. */
export const interval = (days: number) => (days < 30 ? `${days} ngày` : days < 365 ? `${Math.round(days / 30)} tháng` : `${(days / 365).toFixed(1).replace(".0", "").replace(".", ",")} năm`);

export function when(iso: string, now = new Date()) {
  const days = daysUntil(iso, now);
  return days === 0 ? "hôm nay" : days === 1 ? "ngày mai" : `sau ${interval(days)}`;
}

const strengths = ["Mới vào lịch ôn", "Mới nhớ", "Nhớ khá", "Nhớ tốt", "Nhớ lâu"];
export const describe = (card: ReviewState | null) => (card ? `${strengths[card.strength]}. Ôn ${when(card.dueAt)}.` : "Chưa học");

/** Bỏ dấu và chữ hoa cùng luật với trường search của máy chủ. */
export const plain = (text: string) => text.toLowerCase().normalize("NFD").replace(/\p{Mn}/gu, "").replaceAll("đ", "d").trim();
