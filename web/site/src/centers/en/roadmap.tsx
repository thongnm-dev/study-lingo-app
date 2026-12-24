"use client";
import { useParams } from "next/navigation";
import { Study } from "../../study/load";
import { GroupHead, UnitRow } from "../../study/unit";
import { Empty } from "../../ui/state";
import { kinds, lessonHref, type EnglishRoadmap } from "./study";

const Lessons = ({ list }: { list: EnglishRoadmap["chapters"][number]["lessons"] }) => list.length > 0
  ? <ul className="rows">{list.map((l) => <UnitRow key={l.id} unit={l} href={lessonHref(l.id)} kind={kinds[l.type]} />)}</ul>
  : <p className="soon">Các bài của chương này đang được soạn.</p>;

/** EN-02. Lộ trình theo chương. */
export function Roadmap() {
  return (
    <Study<EnglishRoadmap> lang="en" path="/roadmap">
      {({ level, chapters }) => (
        <>
          <title>Lộ trình | Tiếng Anh | LangLoop</title>
          <h1>Lộ trình {level}</h1>
          {chapters.length === 0 && <Empty lang="en" title="Bài học đang được soạn">Các chương {level} sẽ hiện ở đây khi giáo viên duyệt xong.</Empty>}
          {chapters.map((c, i) => <section key={c.id} className="card"><GroupHead group={c} eyebrow={`Chương ${i + 1}`} href={`/en/chapters/${c.id}`} /><Lessons list={c.lessons} /></section>)}
        </>
      )}
    </Study>
  );
}

/** EN-03. Một chương. */
export function Chapter() {
  const { id } = useParams<{ id: string }>();
  return (
    <Study<EnglishRoadmap> lang="en" path="/roadmap">
      {({ chapters }) => {
        const index = chapters.findIndex((c) => c.id === id), chapter = chapters[index];
        if (!chapter) return <Empty lang="en" title="Không tìm thấy chương này">Chương có thể đã được đổi hoặc gỡ xuống.</Empty>;
        return (
          <>
            <title>{`${chapter.titleVi} | Tiếng Anh | LangLoop`}</title>
            <h1>Chương {index + 1}: {chapter.titleVi}</h1>
            <section className="card"><GroupHead group={chapter} eyebrow={`${chapter.lessons.length} bài`} /><Lessons list={chapter.lessons} /></section>
          </>
        );
      }}
    </Study>
  );
}
