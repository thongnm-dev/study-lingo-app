"use client";
import { Plus } from "lucide-react";
import Link from "next/link";
import { useSession } from "../../../../account/session";
import { languages } from "../../../../centers/languages";
import { PendingSync } from "../../../../study/pending";
import { Empty, Mascot, Trio } from "../../../../ui/state";

/** GL-01. Tiến độ, nhiệm vụ và biểu đồ hiện từ khi có bài học. */
export default function Home() {
  const { user, enrollments } = useSession();
  if (enrollments.length === 0) {
    return (
      <>
        <title>Tổng quan | LangLoop</title>
        <h1>Chào {user.displayName}!</h1>
        <Empty title="Bạn muốn bắt đầu với ngôn ngữ nào?" action={<Link href="/languages/add" className="button">Chọn ngôn ngữ</Link>}>
          Mỗi ngôn ngữ có lộ trình và cách học riêng.
        </Empty>
      </>
    );
  }
  const minutes = enrollments.reduce((sum, e) => sum + e.dailyMinutes, 0);
  return (
    <>
      <title>Tổng quan | LangLoop</title>
      <PendingSync />
      <section className="hero">
        <div>
          <h1>Chào {user.displayName}! Hôm nay mình học {minutes} phút nhé.</h1>
          {enrollments.length > 1 && <p>Tổng mục tiêu của {enrollments.length} ngôn ngữ bạn đang học.</p>}
        </div>
        <Trio size={130} />
      </section>
      <ul className="languages" data-count={enrollments.length}>
        {enrollments.map((e) => (
          <li key={e.lang} className="language" data-center={e.lang}>
            <div className="banner"><span lang={languages[e.lang].htmlLang} aria-hidden>{languages[e.lang].sample}</span><span className="halo"><Mascot lang={e.lang} size={130} /></span></div>
            <div className="language-body">
              <h2>{languages[e.lang].name}</h2>
              <p className="muted">Cấp {e.level}, {e.dailyMinutes} phút mỗi ngày</p>
              <Link href={`/${e.lang}`} className="button" aria-label={`Vào học ${languages[e.lang].name}`}>Vào học</Link>
            </div>
          </li>
        ))}
        {enrollments.length < 3 && (
          <li><Link href="/languages/add" className="add-language"><Plus size={28} aria-hidden />Thêm ngôn ngữ</Link></li>
        )}
      </ul>
    </>
  );
}
