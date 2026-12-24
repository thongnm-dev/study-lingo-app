"use client";
import { ArrowLeft } from "lucide-react";
import Link from "next/link";
import { notFound, useParams, useRouter } from "next/navigation";
import { useState } from "react";
import type { Reason } from "../../../../../account/api";
import { FormError, useAction } from "../../../../../account/form";
import { useSession } from "../../../../../account/session";
import { isLang, languages, type Lang } from "../../../../../centers/languages";
import { Mascot } from "../../../../../ui/state";

const reasons: [Reason, string][] = [["travel", "Du lịch"], ["work", "Công việc"], ["exam", "Thi"], ["hobby", "Sở thích"]];
const minuteChoices = [5, 10, 20];
const firstLevel: Record<Lang, string> = { en: "A1", ja: "N5", zh: "HSK 1" };

/** AC-08. Mọi câu có sẵn mặc định. Giờ nhắc học thêm vào khi có thông báo (đợt M7). */
export default function Goal() {
  const { lang } = useParams<{ lang: string }>();
  if (!isLang(lang)) notFound();
  return <GoalForm key={lang} lang={lang} />;
}

function GoalForm({ lang }: { lang: Lang }) {
  const router = useRouter();
  const { allEnrollments, saveEnrollment } = useSession();
  const before = allEnrollments.find((e) => e.lang === lang);
  const editing = before !== undefined && !before.hidden;
  const [reason, setReason] = useState(before?.reason);
  const [minutes, setMinutes] = useState(before?.dailyMinutes ?? 10);
  const [knowsKana, setKnowsKana] = useState(before?.knowsKana ?? false);
  const { busy, error, onSubmit } = useAction();
  const info = languages[lang];
  const save = async () => {
    await saveEnrollment(lang, { reason, dailyMinutes: minutes, hidden: false, ...(lang === "ja" && { knowsKana }) });
    router.push(`/${lang}`);
  };
  return (
    <main className="focus" data-center={lang}>
      <title>{`Mục tiêu học ${info.name.replace("Tiếng", "tiếng")} | LangLoop`}</title>
      <Link href={editing ? `/${lang}` : `/languages/add?lang=${lang}`} className="back"><ArrowLeft size={18} aria-hidden />Quay lại</Link>
      <div className="focus-head"><Mascot lang={lang} size={88} /><h1>Mục tiêu học {info.name.replace("Tiếng", "tiếng")}</h1></div>
      <form onSubmit={onSubmit(save)}>
        <fieldset className="chips"><legend>Vì sao bạn học?</legend>
          {reasons.map(([value, name]) => <label key={value}><input type="radio" name="reason" checked={reason === value} onChange={() => setReason(value)} />{name}</label>)}
        </fieldset>
        <fieldset className="chips"><legend>Mỗi ngày bạn học bao lâu?</legend>
          {minuteChoices.map((m) => <label key={m}><input type="radio" name="minutes" checked={minutes === m} onChange={() => setMinutes(m)} />{m} phút</label>)}
        </fieldset>
        {lang === "ja" && (
          <fieldset className="chips stacked"><legend>Bạn đã biết gì chưa?</legend>
            <label><input type="radio" name="start" checked={!knowsKana} onChange={() => setKnowsKana(false)} />Mới bắt đầu, học từ Hiragana</label>
            <label><input type="radio" name="start" checked={knowsKana} onChange={() => setKnowsKana(true)} />Tôi đã biết Kana</label>
          </fieldset>
        )}
        <p className="muted">Bạn bắt đầu ở cấp {before?.level ?? firstLevel[lang]}. Các cấp cao hơn sẽ mở khi có bài học.</p>
        <FormError error={error} />
        <button className="button wide-button" disabled={busy}>{busy ? "Đang lưu…" : editing ? "Lưu mục tiêu" : "Vào học"}</button>
      </form>
    </main>
  );
}
