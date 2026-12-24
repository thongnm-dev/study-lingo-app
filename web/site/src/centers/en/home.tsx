import { BookOpen, Headphones, Mic, PencilLine } from "lucide-react";
import Link from "next/link";

const skills = [
  [Headphones, "Nghe", "Hội thoại ngắn, nghe lại và đổi tốc độ"], [Mic, "Nói", "Ghi âm rồi so với giọng mẫu"],
  [BookOpen, "Đọc", "Chạm vào từ để tra nghĩa"], [PencilLine, "Viết", "Sắp xếp và dựng câu"],
] as const;

/** Phần riêng của trang chủ tiếng Anh: bốn kỹ năng đứng ngang nhau. */
export function EnglishHome() {
  return (
    <section className="card">
      <h2>Bốn kỹ năng</h2>
      <ul className="tiles tiles-4">
        {skills.map(([Icon, name, about]) => (
          <li key={name} className="tile"><span className="badge"><Icon aria-hidden /></span><h3>{name}</h3><p className="muted">{about}</p></li>
        ))}
      </ul>
      <Link className="more" href="/en/skills">Mở kỹ năng</Link>
    </section>
  );
}
