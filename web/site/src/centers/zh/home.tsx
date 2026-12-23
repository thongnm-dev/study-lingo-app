import Link from "next/link";

const tones = [
  ["Thanh 1", "mā", "ngang, cao", "M6 12 H94"], ["Thanh 2", "má", "đi lên", "M6 40 Q50 36 94 12"],
  ["Thanh 3", "mǎ", "thấp, xuống rồi lên", "M6 34 Q36 66 56 48 T94 22"], ["Thanh 4", "mà", "đi xuống", "M6 10 Q60 22 94 54"],
] as const;

/** Phần riêng của trang chủ tiếng Trung: luyện tai với bốn thanh trước. */
export function ChineseHome() {
  return (
    <section className="card">
      <h2>Tai nghe thanh điệu</h2>
      <p className="muted">Cùng âm &ldquo;ma&rdquo;, đổi thanh là đổi nghĩa.</p>
      <ul className="tiles tiles-4">
        {tones.map(([name, sample, shape, path]) => (
          <li key={name} className="tile">
            <h3>{name}</h3>
            <svg viewBox="0 0 100 60" className="tone" aria-hidden>
              {[10, 20, 30, 40, 50].map((y) => <path key={y} d={`M0 ${y} H100`} className="tone-line" />)}
              <path d={path} />
            </svg>
            <p><b lang="zh-Latn-pinyin">{sample}</b> <span className="muted">{shape}</span></p>
          </li>
        ))}
      </ul>
      <Link className="more" href="/zh/tones">Mở phần 4 thanh</Link>
    </section>
  );
}
