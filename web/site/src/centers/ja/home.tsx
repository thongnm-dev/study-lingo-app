import Link from "next/link";

const scripts = [
  ["hiragana", "あ", "Hiragana", "46 chữ cơ bản, học đầu tiên"], ["katakana", "ア", "Katakana", "46 chữ, dùng cho từ mượn"],
  ["kanji", "字", "Kanji N5", "Có âm Hán Việt để dễ nhớ"],
] as const;

/** Phần riêng của trang chủ tiếng Nhật: chữ viết là cửa vào. */
export function JapaneseHome() {
  return (
    <section className="card">
      <h2>Nhà chữ viết</h2>
      <ul className="tiles tiles-3">
        {scripts.map(([slug, glyph, name, about]) => (
          <li key={slug}><Link href={`/ja/${slug}`} className="tile"><span className="badge glyph" lang="ja" aria-hidden>{glyph}</span><h3>{name}</h3><p className="muted">{about}</p></Link></li>
        ))}
      </ul>
    </section>
  );
}
