"use client";
import { Check, Lock } from "lucide-react";
import Link from "next/link";
import { notFound, useParams, useRouter } from "next/navigation";
import { useEffect, useState, type ReactNode } from "react";
import { api, ApiError, type Language } from "../account/api";
import { useSession } from "../account/session";
import { CenterShell } from "../shell/nav";
import { Empty, ErrorCard, Mascot } from "../ui/state";
import { languages, type CenterMenu } from "./languages";

/** Chỉ mở trung tâm đã thêm. Chưa thêm thì tới màn chọn với ngôn ngữ này được chọn sẵn. */
export function Center({ menu, children }: { menu: CenterMenu; children: ReactNode }) {
  const { enrollments, openCenter } = useSession();
  const router = useRouter();
  const enrolled = enrollments.some((e) => e.lang === menu.lang);
  useEffect(() => {
    if (!enrolled) router.replace(`/languages/add?lang=${menu.lang}`);
    // Chỉ ảnh hưởng thứ tự trên Tổng quan, nên lỗi mạng không cần báo.
    else openCenter(menu.lang).catch(() => {});
  }, [enrolled, menu.lang]);
  return enrolled ? <CenterShell menu={menu}>{children}</CenterShell> : null;
}

/** Trang chủ trung tâm: khung chung, phần giữa do từng ngôn ngữ quyết định. */
export function CenterHome({ menu, roadmap, children }: { menu: CenterMenu; roadmap: string; children: ReactNode }) {
  const enrollment = useSession().enrollments.find((e) => e.lang === menu.lang)!;
  const info = languages[menu.lang];
  return (
    <>
      <title>{`${info.name} | LangLoop`}</title>
      <section className="hero">
        <div>
          <h1>{info.name}, cấp {enrollment.level}</h1>
          <p>Mục tiêu {enrollment.dailyMinutes} phút mỗi ngày. Bài học đầu tiên đang được soạn và sẽ hiện ở đây.</p>
          <Link href={`/languages/${menu.lang}/goal`} className="button on-hero">Đổi mục tiêu</Link>
        </div>
        <span className="halo"><Mascot lang={menu.lang} size={190} /></span>
      </section>
      {children}
      <section className="card"><h2>{roadmap}</h2><Levels lang={menu.lang} current={enrollment.level} kana={menu.lang === "ja" ? enrollment.knowsKana : undefined} /></section>
    </>
  );
}

function Levels({ lang, current, kana }: { lang: CenterMenu["lang"]; current: string; kana?: boolean }) {
  const [levels, setLevels] = useState<Language["levels"] | null>(null);
  const [error, setError] = useState("");
  const load = () => {
    setError("");
    api.languages().then((all) => setLevels(all.find((l) => l.lang === lang)?.levels ?? []),
      (e: unknown) => setError(e instanceof ApiError ? e.message : "Có lỗi xảy ra. Bạn thử lại nhé."));
  };
  useEffect(load, [lang]);
  if (error) return <ErrorCard message={error} onRetry={load} />;
  if (!levels) return <p className="loading" role="status">Đang tải…</p>;
  return (
    <ol className="levels">
      {kana !== undefined && <li data-state={kana ? "done" : "current"}><span>{kana ? <Check size={18} aria-hidden /> : <i />}</span><b>Kana</b><small>{kana ? "Đã biết" : "Bắt đầu ở đây"}</small></li>}
      {levels.map((l) => {
        const here = l.code === current && kana !== false;
        return (
          <li key={l.code} data-state={here ? "current" : "locked"}>
            <span>{here ? <i /> : <Lock size={16} aria-hidden />}</span><b>{l.code}</b>
            <small>{here ? "Bắt đầu ở đây" : l.code === current ? "Sau Kana" : "Sắp có"}</small>
          </li>
        );
      })}
    </ol>
  );
}

/** Trang của một mục chưa có nội dung. Các đợt sau thay từng mục bằng trang thật. */
export function SectionPage({ menu }: { menu: CenterMenu }) {
  const { section } = useParams<{ section: string }>();
  const found = menu.sections.find((s) => s.slug !== "" && s.slug === section);
  if (!found) notFound();
  return (
    <>
      <title>{`${found.label} | ${languages[menu.lang].name} | LangLoop`}</title>
      <h1>{found.label}</h1>
      <Empty lang={menu.lang} title="Phần này đang được xây" action={<Link href={`/${menu.lang}`} className="button secondary">Về trang chủ {languages[menu.lang].name}</Link>}>{found.about}</Empty>
    </>
  );
}
