import type { Metadata } from "next";
import Link from "next/link";

export const metadata: Metadata = { title: "Giới thiệu" };

const points = [
  ["Ba ngôn ngữ, ba cách học riêng", "Tiếng Anh cân bằng bốn kỹ năng, tiếng Nhật bắt đầu từ chữ viết, tiếng Trung bắt đầu từ thanh điệu."],
  ["Học ngắn, ôn đúng lúc", "Chọn 5, 10 hoặc 20 phút mỗi ngày."],
  ["Giải thích bằng tiếng Việt", "Kanji và Hán tự có âm Hán Việt để dễ nhớ."],
] as const;

export default function Welcome() {
  return (
    <main className="account">
      <h1>Học tiếng Anh, Nhật, Trung theo cách của từng ngôn ngữ</h1>
      <ul className="points">{points.map(([title, text]) => <li key={title}><b>{title}</b><span className="muted">{text}</span></li>)}</ul>
      <Link href="/register" className="button wide-button">Bắt đầu</Link>
      <p>Đã có tài khoản? <Link href="/login">Đăng nhập</Link></p>
    </main>
  );
}
