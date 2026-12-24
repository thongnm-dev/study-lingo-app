"use client";
import { useParams } from "next/navigation";
import { Study } from "../../study/load";
import { GroupHead, UnitRow } from "../../study/unit";
import { Empty } from "../../ui/state";
import { lessonHref, tracks, type JapaneseRoadmap, type Track } from "./study";

type Stage = JapaneseRoadmap["stages"][number];

/** Bài trong chặng xếp theo tuyến: chữ viết, từ vựng, ngữ pháp, kỹ năng. */
function Tracks({ stage }: { stage: Stage }) {
  if (stage.lessons.length === 0) return <p className="soon">Các bài của chặng này đang được soạn.</p>;
  return (Object.keys(tracks) as Track[]).map((track) => {
    const lessons = stage.lessons.filter((l) => l.track === track);
    return lessons.length > 0 && (
      <section key={track} className="track">
        <h3>{tracks[track]}</h3>
        <ul className="rows">{lessons.map((l) => <UnitRow key={l.id} unit={l} href={lessonHref(l.id)} kind={tracks[track]} />)}</ul>
      </section>
    );
  });
}

const name = (stages: Stage[], stage: Stage) => `Chặng ${stages.indexOf(stage) + (stages[0]?.kana ? 0 : 1)}`;

/** JA-02. Lộ trình theo chặng, chặng Kana đứng đầu. */
export function Roadmap() {
  return (
    <Study<JapaneseRoadmap> lang="ja" path="/roadmap">
      {({ level, stages }) => (
        <>
          <title>Lộ trình | Tiếng Nhật | LangLoop</title>
          <h1>Lộ trình {level}</h1>
          {stages.length === 0 && <Empty lang="ja" title="Bài học đang được soạn">Các chặng {level} sẽ hiện ở đây khi giáo viên duyệt xong.</Empty>}
          {stages.map((s) => <section key={s.id} className="card"><GroupHead group={s} eyebrow={name(stages, s)} href={`/ja/stages/${s.id}`} /><Tracks stage={s} /></section>)}
        </>
      )}
    </Study>
  );
}

/** JA-03. Một chặng. */
export function StagePage() {
  const { id } = useParams<{ id: string }>();
  return (
    <Study<JapaneseRoadmap> lang="ja" path="/roadmap">
      {({ stages }) => {
        const stage = stages.find((s) => s.id === id);
        if (!stage) return <Empty lang="ja" title="Không tìm thấy chặng này">Chặng có thể đã được đổi hoặc gỡ xuống.</Empty>;
        return (
          <>
            <title>{`${stage.titleVi} | Tiếng Nhật | LangLoop`}</title>
            <h1>{name(stages, stage)}: {stage.titleVi}</h1>
            <section className="card"><GroupHead group={stage} eyebrow={`${stage.lessons.length} bài`} /><Tracks stage={stage} /></section>
          </>
        );
      }}
    </Study>
  );
}
