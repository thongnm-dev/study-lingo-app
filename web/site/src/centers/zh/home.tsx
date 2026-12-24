"use client";
import Link from "next/link";
import { useStudy } from "../../study/load";
import { CenterHome } from "../center";
import { menu } from "./menu";
import { stepHref, type ChineseRoadmap } from "./study";

const tones = [
  ["Thanh 1", "mā", "ngang, cao", "M6 12 H94"], ["Thanh 2", "má", "đi lên", "M6 40 Q50 36 94 12"],
  ["Thanh 3", "mǎ", "thấp, xuống rồi lên", "M6 34 Q36 66 56 48 T94 22"], ["Thanh 4", "mà", "đi xuống", "M6 10 Q60 22 94 54"],
] as const;

/** ZH-01. Phần riêng của trang chủ tiếng Trung: luyện tai với bốn thanh trước. */
export function ChineseHome() {
  const study = useStudy<ChineseRoadmap>("zh", "/roadmap");
  const next = study.data?.next;
  return (
    <CenterHome menu={menu} roadmap="Lộ trình HSK" study={study}
      next={next ? { href: stepHref(next.textUnitId, next.id), title: next.textUnitTitleVi, detail: `Bước ${next.number}/5: ${next.titleVi}, khoảng ${next.minutes} phút.`, started: next.state === "in_progress" || next.number > 1 } : null}>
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
    </CenterHome>
  );
}
