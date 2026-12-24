"use client";
import Link from "next/link";
import { useStudy } from "../../study/load";
import { when } from "../../study/schedule";
import { ProgressBar } from "../../study/unit";
import { ErrorCard } from "../../ui/state";
import { dueText, learned, nextRow, practiceHref, scriptNames } from "./script";
import { StrokeSource } from "./strokes";
import type { KanaEntry, KanjiEntry, Script, ScriptDue } from "./study";

/** Lịch ôn chữ hôm nay. Trên trang chủ chỉ hiện khi có chữ cần ôn. */
export function ScriptReviewCard({ onlyDue }: { onlyDue?: boolean }) {
  const { data } = useStudy<ScriptDue>("ja", "/script/reviews/due");
  if (!data || (onlyDue && data.total === 0)) return null;
  return (
    <section className="card review-card">
      <div>
        <h2>{data.total ? "Ôn chữ hôm nay" : "Ôn chữ"}</h2>
        <p className="muted">{data.total ? `${dueText(data)} đến hạn` : data.nextAt ? `Chưa có chữ cần ôn. Chữ kế tiếp ${when(data.nextAt)}.` : "Học hoặc viết đúng chữ nào thì chữ đó vào lịch ôn."}</p>
      </div>
      {data.total > 0 && <Link className="button" href="/ja/writing/review">Bắt đầu ôn</Link>}
    </section>
  );
}

const about: Record<Script | "kanji", { glyph: string; role: string; list: string; when: string }> = {
  hiragana: { glyph: "あ", role: "Chữ mềm, gốc Nhật. Học đầu tiên.", list: "Bảng chữ", when: "" },
  katakana: { glyph: "ア", role: "Dùng cho từ mượn và tên riêng.", list: "Bảng chữ", when: "Nên học sau khi thuộc Hiragana." },
  kanji: { glyph: "字", role: "Chữ mang nghĩa, có âm Hán Việt để dễ nhớ.", list: "Danh mục", when: "Nên học sau khi đọc được Kana." },
};

/** Ba hệ chữ kèm tiến độ, dùng ở trang chủ và Nhà chữ viết. */
export function Scripts() {
  const kana = useStudy<{ items: KanaEntry[] }>("ja", "/kana"), kanji = useStudy<{ level: string; items: KanjiEntry[] }>("ja", "/kanji");
  if (kana.error) return <ErrorCard message={kana.error.message} onRetry={kana.retry} />;
  const basic = (script: Script) => kana.data?.items.filter((k) => k.script === script && k.group === "basic") ?? [];
  const known = learned(basic("hiragana")) + learned(basic("katakana"));
  return (
    <>
      <ul className="tiles tiles-3">
        {(["hiragana", "katakana", "kanji"] as const).map((script) => {
          const list = script === "kanji" ? kanji.data?.items ?? [] : basic(script), info = about[script];
          const row = script === "kanji" ? list.filter((k) => !k.cards.write).slice(0, 5) : nextRow(list as KanaEntry[])?.cells ?? [];
          const practice = row.length ? row : list.slice(0, 5);
          return (
            <li key={script} className="tile script-tile">
              <div className="with-icon"><span className="badge glyph" lang="ja" aria-hidden>{info.glyph}</span><h3>{scriptNames[script]}{script === "kanji" && kanji.data && ` ${kanji.data.level}`}</h3></div>
              <p className="muted">{info.role} {learned(list) === 0 && known < 46 && info.when}</p>
              {list.length > 0 && <ProgressBar progress={{ done: learned(list), total: list.length }} label={`Đã học ${scriptNames[script]}`} />}
              <div className="two-buttons">
                <Link className="button secondary small" href={`/ja/${script}`}>{info.list}</Link>
                {practice.length > 0 && <Link className="button small" href={practiceHref(script, practice.map((k) => k.symbol))}>Luyện viết</Link>}
              </div>
            </li>
          );
        })}
      </ul>
      {kana.data && known < 92 && <p className="home-links"><Link className="more" href="/ja/writing/test">Tôi đã biết Kana, cho tôi làm bài kiểm tra ngắn</Link></p>}
    </>
  );
}

/** JA-05. Nhà chữ viết. */
export function WritingHome() {
  return (
    <>
      <title>Nhà chữ viết | Tiếng Nhật | LangLoop</title>
      <h1>Nhà chữ viết</h1>
      <ScriptReviewCard />
      <Scripts />
      <StrokeSource />
    </>
  );
}
