"use client";
import Link from "next/link";
import { useRouter, useSearchParams } from "next/navigation";
import { Suspense, useState } from "react";
import { useSession } from "../../../../account/session";
import { isLang, languages, langs, type Lang } from "../../../../centers/languages";
import { Empty, Mascot } from "../../../../ui/state";

/** AC-07. Chọn một ngôn ngữ rồi đặt mục tiêu. Ngôn ngữ đang học mở thẳng trung tâm. */
function AddLanguage() {
  const { enrollments } = useSession();
  const router = useRouter();
  const wanted = useSearchParams().get("lang") ?? "";
  const [chosen, setChosen] = useState<Lang | null>(isLang(wanted) ? wanted : null);
  const learning = (lang: Lang) => enrollments.some((e) => e.lang === lang);
  if (langs.every(learning)) {
    return <main className="center-page"><Empty title="Bạn đang học tất cả" action={<Link href="/home" className="button">Về Tổng quan</Link>}>LangLoop hiện có ba ngôn ngữ và bạn đã thêm đủ.</Empty></main>;
  }
  return (
    <main className="focus wide">
      <title>Chọn ngôn ngữ | LangLoop</title>
      <h1>Bạn muốn học ngôn ngữ nào?</h1>
      <form onSubmit={(e) => { e.preventDefault(); if (chosen) router.push(learning(chosen) ? `/${chosen}` : `/languages/${chosen}/goal`); }}>
        <fieldset className="choices">
          <legend className="sr-only">Ngôn ngữ</legend>
          {langs.map((lang) => (
            <label key={lang} className="choice" data-center={lang}>
              <input type="radio" name="lang" value={lang} checked={chosen === lang} onChange={() => setChosen(lang)} />
              <span className="banner"><span className="halo"><Mascot lang={lang} size={130} /></span></span>
              <span className="choice-body"><b>{languages[lang].name}</b><span className="muted">{languages[lang].pitch}</span>{learning(lang) && <span className="tag">Đang học</span>}</span>
            </label>
          ))}
        </fieldset>
        <p className="muted">Bạn có thể thêm ngôn ngữ khác sau.</p>
        <button className="button wide-button" disabled={!chosen}>Tiếp tục</button>
        {enrollments.length > 0 && <Link href="/home" className="button text">Để sau</Link>}
      </form>
    </main>
  );
}

export default function Page() {
  return <Suspense><AddLanguage /></Suspense>;
}
