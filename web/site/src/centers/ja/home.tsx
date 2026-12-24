"use client";
import Link from "next/link";
import { useStudy } from "../../study/load";
import { CenterHome } from "../center";
import { menu } from "./menu";
import { lessonHref, tracks, type JapaneseRoadmap } from "./study";
import { ScriptReviewCard, Scripts } from "./writing";

/** JA-01. Phần riêng của trang chủ tiếng Nhật: chữ viết là cửa vào. */
export function JapaneseHome() {
  const study = useStudy<JapaneseRoadmap>("ja", "/roadmap");
  const next = study.data?.next;
  return (
    <CenterHome menu={menu} roadmap="Đường lên JLPT" study={study}
      next={next ? { href: lessonHref(next.id), title: next.titleVi, detail: `Chặng ${next.stageTitleVi}. ${tracks[next.track]}, khoảng ${next.minutes} phút.`, started: next.state === "in_progress" } : null}>
      <ScriptReviewCard onlyDue />
      <section className="card">
        <h2><Link href="/ja/writing">Nhà chữ viết</Link></h2>
        <Scripts />
      </section>
    </CenterHome>
  );
}
