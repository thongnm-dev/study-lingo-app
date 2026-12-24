"use client";
import { Check, ChevronRight, Plus, Search } from "lucide-react";
import Link from "next/link";
import { useParams } from "next/navigation";
import { useEffect, useState, type ReactNode } from "react";
import { ApiError, call } from "../account/api";
import { languages, type Lang } from "../centers/languages";
import { Empty } from "../ui/state";
import { Study, useStudy } from "./load";
import { describe, plain, when } from "./schedule";
import type { LibraryItem, ReviewState } from "./types";
import { DraftTag, ProgressBar } from "./unit";

export type Kind = "vocabulary" | "grammar";
const names: Record<Kind, { title: string; unit: string; search: string }> = {
  vocabulary: { title: "Từ vựng", unit: "từ", search: "Tìm từ" },
  grammar: { title: "Ngữ pháp", unit: "mẫu câu", search: "Tìm mẫu câu" },
};

interface Summary { vocab: number; grammar: number; nextAt: string | null }
const count = ({ vocab, grammar }: Summary) => [vocab && `${vocab} từ`, grammar && `${grammar} mẫu câu`].filter(Boolean).join(", ");

/** Thẻ "Cần ôn". Trên trang chủ chỉ hiện khi có thẻ, để không lấn việc học tiếp. */
export function ReviewCard({ lang, onlyDue }: { lang: Lang; onlyDue?: boolean }) {
  const { data } = useStudy<Summary>(lang, "/reviews/summary");
  if (!data || (onlyDue && data.vocab + data.grammar === 0)) return null;
  const due = count(data);
  return (
    <section className="card review-card">
      <div>
        <h2>{due ? "Cần ôn hôm nay" : "Ôn tập"}</h2>
        <p className="muted">{due || (data.nextAt ? `Hôm nay bạn đã ôn xong. Thẻ kế tiếp ${when(data.nextAt)}.` : "Học xong một bài thì từ và mẫu câu của bài vào lịch ôn.")}</p>
      </div>
      {due && <Link className="button" href={`/${lang}/review`}>Ôn ngay</Link>}
    </section>
  );
}

/** Bốn chấm mức nhớ. Phần chữ đi kèm nói đủ ý nên chấm chỉ để nhìn. */
function Strength({ card }: { card: ReviewState | null }) {
  return <span className="strength" aria-hidden>{[1, 2, 3, 4].map((n) => <i key={n} data-on={(card?.strength ?? 0) >= n || undefined} />)}</span>;
}

interface Row { text: ReactNode; reading?: ReactNode; vi: ReactNode }
interface LibraryProps<T> {
  lang: Lang; kind: Kind;
  /** Nhóm của một mục trên lộ trình. Các mục cùng nhóm luôn đứng liền nhau. */
  group: (item: T) => { id: string; title: string };
  row: (item: T) => Row;
  /** Tên nút ẩn hiện cách đọc, ví dụ Pinyin. Không có thì không hiện nút. */
  reading?: string;
}

/** Danh mục từ hoặc mẫu câu của cấp đang học, theo thứ tự lộ trình. Luôn mở, không phụ thuộc bài đã học. */
export function Library<T extends LibraryItem>({ lang, kind, group, row, reading }: LibraryProps<T>) {
  const [query, setQuery] = useState("");
  const [fresh, setFresh] = useState(false);
  const [read, setRead] = useState(true);
  const name = names[kind];
  return (
    <>
      <title>{`${name.title} | ${languages[lang].name} | LangLoop`}</title>
      <Study<{ level: string; items: T[] }> lang={lang} path={`/${kind}`}>
        {({ level, items }) => {
          if (items.length === 0) return <><h1>{name.title} {level}</h1><Empty lang={lang} title="Nội dung đang được soạn">{name.title} {level} sẽ hiện ở đây khi giáo viên duyệt xong.</Empty></>;
          const wanted = plain(query);
          const found = items.filter((i) => (!fresh || !i.card) && i.search.includes(wanted));
          const groups: { id: string; title: string; items: T[] }[] = [];
          for (const item of found) {
            const g = group(item);
            if (groups.at(-1)?.id !== g.id) groups.push({ ...g, items: [] });
            groups.at(-1)!.items.push(item);
          }
          return (
            <>
              <h1>{name.title} {level}</h1>
              <ReviewCard lang={lang} />
              <div className="filters">
                <label className="search"><Search size={20} aria-hidden /><span className="sr-only">{name.search}</span>
                  <input type="search" placeholder={name.search} value={query} autoCapitalize="none" autoCorrect="off" onChange={(e) => setQuery(e.target.value)} /></label>
                <button type="button" className="toggle" aria-pressed={fresh} onClick={() => setFresh(!fresh)}>Chưa học</button>
                {reading && <button type="button" className="toggle" aria-pressed={read} onClick={() => setRead(!read)}>{reading}</button>}
              </div>
              {found.length === 0 && (
                <Empty lang={lang} title={`Không thấy ${name.unit} nào`} action={<button type="button" className="button secondary" onClick={() => { setQuery(""); setFresh(false); }}>Xóa bộ lọc</button>}>
                  Bạn gõ không cần dấu, bằng tiếng Việt hoặc {{ en: "tiếng Anh", ja: "Kana, romaji", zh: "chữ Hán, pinyin" }[lang]} đều được.
                </Empty>
              )}
              <div className="columns">
                {groups.map((g) => (
                  <section key={g.id} className="card">
                    <h2>{g.title}</h2>
                    <ProgressBar progress={{ done: g.items.filter((i) => i.card).length, total: g.items.length }} label={`Đã học trong ${g.title}`} />
                    <ul className="rows">
                      {g.items.map((item) => {
                        const { text, reading: sound, vi } = row(item);
                        return (
                          <li key={item.id}>
                            <Link className="row unit" href={`/${lang}/${kind}/${item.id}`}>
                              <span><b className="entry">{text}</b>{read && sound && <small>{sound}</small>}<small className="muted">{vi}</small><span className="sr-only">{describe(item.card)}</span></span>
                              <Strength card={item.card} /><ChevronRight aria-hidden />
                            </Link>
                          </li>
                        );
                      })}
                    </ul>
                  </section>
                ))}
              </div>
            </>
          );
        }}
      </Study>
    </>
  );
}

interface EntryProps<T> { lang: Lang; kind: Kind; name: (item: T) => string; view: (item: T) => ReactNode; lesson: (item: T) => { href: string; title: string }; tools?: ReactNode }

/** Chi tiết một từ hoặc mẫu câu. */
export function Entry<T extends LibraryItem>({ lang, kind, name, view, lesson, tools }: EntryProps<T>) {
  const { id } = useParams<{ id: string }>();
  return (
    <Study<T> lang={lang} path={`/${kind}/${id}`} key={id}>
      {(item) => (
        <article className="entry-page">
          <title>{`${name(item)} | ${languages[lang].name} | LangLoop`}</title>
          <div className="stage-top"><Link className="back" href={`/${lang}/${kind}`}>Về {names[kind].title.toLowerCase()}</Link>{tools}</div>
          <div className="lesson-card"><DraftTag draft={item.lesson.draft} />{view(item)}</div>
          <Schedule lang={lang} item={item} />
          <div className="entry-actions">
            {kind === "grammar" && <Link className="button" href={`/${lang}/grammar/${item.id}/practice`}>Luyện tập</Link>}
            {item.lesson.state === "locked"
              ? <p className="muted">Có trong bài &ldquo;{lesson(item).title}&rdquo;, sẽ mở khi bạn học tới.</p>
              : <Link className="button secondary" href={lesson(item).href}>Mở bài: {lesson(item).title}</Link>}
          </div>
        </article>
      )}
    </Study>
  );
}

export const saveItem = (lang: Lang, id: string) => call("POST", `/${lang}/saved-items`, { itemId: id });

/** Mức nhớ, hoặc nút đưa vào lịch ôn. */
function Schedule({ lang, item }: { lang: Lang; item: LibraryItem }) {
  const [saved, setSaved] = useState(false);
  const [error, setError] = useState("");
  useEffect(() => { setSaved(false); setError(""); }, [item.id]);
  if (item.card) return <p className="schedule"><Strength card={item.card} />{describe(item.card)}</p>;
  if (saved) return <p className="schedule" role="status"><Check aria-hidden />Đã vào lịch ôn hôm nay.</p>;
  const save = () => {
    setError("");
    saveItem(lang, item.id).then(() => setSaved(true), (e: unknown) => setError(e instanceof ApiError ? e.message : "Có lỗi xảy ra. Bạn thử lại nhé."));
  };
  return <div><button type="button" className="button secondary" onClick={save}><Plus size={20} aria-hidden />Lưu để ôn</button><p className="error" role="alert">{error}</p></div>;
}
