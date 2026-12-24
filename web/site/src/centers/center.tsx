"use client";
import { Check, Lock } from "lucide-react";
import Link from "next/link";
import { notFound, useParams, usePathname, useRouter } from "next/navigation";
import { useEffect, useState, type ReactNode } from "react";
import { api, ApiError, type Language } from "../account/api";
import { useSession } from "../account/session";
import { CenterShell } from "../shell/nav";
import { ReviewCard } from "../study/library";
import { PendingSync } from "../study/pending";
import type { Progress } from "../study/types";
import { percent } from "../study/unit";
import { Empty, ErrorCard, Mascot } from "../ui/state";
import { languages, type CenterMenu } from "./languages";

/** Đường dẫn của màn học: một bài tiếng Anh, tiếng Nhật, một bước tiếng Trung, phần luyện mẫu câu và màn ôn, luyện viết chữ. */
const playing = /^\/(en|ja)\/lessons\/|^\/ja\/((hiragana|katakana|kanji)\/practice|writing\/(review|test))$|^\/zh\/units\/[^/]+\/steps\/|^\/(en|ja|zh)\/(review$|grammar\/[^/]+\/practice$)/;

/** Chỉ mở trung tâm đã thêm. Chưa thêm thì tới màn chọn với ngôn ngữ này được chọn sẵn. */
export function Center({ menu, children }: { menu: CenterMenu; children: ReactNode }) {
  const { enrollments, openCenter } = useSession();
  const router = useRouter();
  const path = usePathname();
  const enrolled = enrollments.some((e) => e.lang === menu.lang);
  useEffect(() => {
    if (!enrolled) router.replace(`/languages/add?lang=${menu.lang}`);
    // Chỉ ảnh hưởng thứ tự trên Tổng quan, nên lỗi mạng không cần báo.
    else openCenter(menu.lang).catch(() => {});
  }, [enrolled, menu.lang]);
  if (!enrolled) return null;
  // Trong lúc học thì ẩn menu để tập trung vào bài.
  return playing.test(path) ? children : <CenterShell menu={menu}>{children}</CenterShell>;
}

/** Bài nên học tiếp, do từng trung tâm mô tả theo cấu trúc của mình. */
export interface NextUp { href: string; title: string; detail: string; started: boolean }

interface CenterHomeProps {
  menu: CenterMenu; roadmap: string;
  study: { data: { level: string; progress: Progress } | null; error: ApiError | null; retry: () => void };
  next: NextUp | null; children: ReactNode;
}

/** Trang chủ trung tâm: học tiếp là việc chính, phần giữa do từng ngôn ngữ quyết định. */
export function CenterHome({ menu, roadmap, study, next, children }: CenterHomeProps) {
  const enrollment = useSession().enrollments.find((e) => e.lang === menu.lang)!;
  const info = languages[menu.lang];
  const { data, error, retry } = study;
  return (
    <>
      <title>{`${info.name} | LangLoop`}</title>
      <PendingSync />
      <section className="hero">
        <div>
          <p>{info.name}, cấp {enrollment.level}. Mục tiêu {enrollment.dailyMinutes} phút mỗi ngày.</p>
          {next ? (
            <>
              <h1>{next.title}</h1>
              <p>{next.detail}</p>
              <Link href={next.href} className="button on-hero">{next.started ? "Học tiếp" : "Bắt đầu học"}</Link>
            </>
          ) : (
            <>
              <h1>{!data && !error ? "Đang tìm bài cho bạn…" : error ? "Chưa tải được bài học" : data?.progress.total ? "Bạn đã học hết bài hiện có" : "Bài học đầu tiên đang được soạn"}</h1>
              {error && <><p role="alert">{error.message}</p><button type="button" className="button on-hero" onClick={retry}>Thử lại</button></>}
              {data && <p>{data.progress.total ? "Bài mới sẽ hiện ở đây. Trong lúc chờ, bạn mở lộ trình để ôn lại." : "Bài sẽ hiện ở đây khi giáo viên duyệt xong."}</p>}
              {data && <Link href={`/${menu.lang}/roadmap`} className="button on-hero">Mở lộ trình</Link>}
            </>
          )}
        </div>
        <span className="halo"><Mascot lang={menu.lang} size={190} /></span>
      </section>
      <ReviewCard lang={menu.lang} onlyDue />
      {children}
      <section className="card">
        <h2>{roadmap}</h2>
        <Levels lang={menu.lang} current={enrollment.level} progress={data?.progress} kana={menu.lang === "ja" ? enrollment.knowsKana : undefined} />
        <p className="home-links"><Link className="more" href={`/${menu.lang}/roadmap`}>Mở lộ trình</Link><Link className="more" href={`/languages/${menu.lang}/goal`}>Đổi mục tiêu</Link></p>
      </section>
    </>
  );
}

function Levels({ lang, current, progress, kana }: { lang: CenterMenu["lang"]; current: string; progress?: Progress; kana?: boolean }) {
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
            <small>{here ? (progress?.done ? `Xong ${percent(progress)}%` : "Bắt đầu ở đây") : l.code === current ? "Sau Kana" : "Sắp có"}</small>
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
