"use client";
import Link from "next/link";
import { useStudy } from "../../study/load";
import { CenterHome } from "../center";
import { menu } from "./menu";
import { skills } from "./skills";
import { kinds, lessonHref, type EnglishRoadmap } from "./study";

/** EN-01. Phần riêng của trang chủ tiếng Anh: bốn kỹ năng đứng ngang nhau. */
export function EnglishHome() {
  const study = useStudy<EnglishRoadmap>("en", "/roadmap");
  const next = study.data?.next;
  return (
    <CenterHome menu={menu} roadmap="Lộ trình CEFR" study={study}
      next={next ? { href: lessonHref(next.id), title: next.titleVi, detail: `${next.chapterTitleVi}. ${kinds[next.type]}, khoảng ${next.minutes} phút.`, started: next.state === "in_progress" } : null}>
      <section className="card">
        <h2>Bốn kỹ năng</h2>
        <ul className="tiles tiles-4">
          {skills.map(({ type, icon: Icon, about }) => (
            <li key={type}><Link href={`/en/skills#${type}`} className="tile"><span className="badge"><Icon aria-hidden /></span><h3>{kinds[type]}</h3><p className="muted">{about}</p></Link></li>
          ))}
        </ul>
      </section>
    </CenterHome>
  );
}
