"use client";
import Link from "next/link";
import { useParams } from "next/navigation";
import { Study } from "../../study/load";
import type { State } from "../../study/types";
import { GroupHead, UnitRow } from "../../study/unit";
import { Empty } from "../../ui/state";
import { Dialogue } from "./dialogue";
import { stepHref, unitHref, type ChineseRoadmap, type TextUnit, type TextUnitDetail } from "./study";

const stateNames: Record<State, string> = { locked: "còn khóa", open: "chưa học", in_progress: "đang học dở", completed: "đã xong" };

/** Năm bước của một bài khóa trên một hàng, để thấy ngay đang ở đâu. */
function Steps({ unit }: { unit: TextUnit }) {
  return (
    <ol className="steps">
      {unit.steps.map((s, i) => {
        const body = <><span className="unit-state" data-state={s.state}>{i + 1}</span><small>{s.titleVi}<span className="sr-only">, {stateNames[s.state]}</span></small></>;
        return <li key={s.id}>{s.state === "locked" ? body : <Link href={stepHref(unit.id, s.id)}>{body}</Link>}</li>;
      })}
    </ol>
  );
}

/** ZH-02. Lộ trình theo bài khóa. */
export function Roadmap() {
  return (
    <Study<ChineseRoadmap> lang="zh" path="/roadmap">
      {({ level, units }) => (
        <>
          <title>Lộ trình | Tiếng Trung | LangLoop</title>
          <h1>Lộ trình {level}</h1>
          {units.length === 0 && <Empty lang="zh" title="Bài học đang được soạn">Các bài khóa {level} sẽ hiện ở đây khi giáo viên duyệt xong.</Empty>}
          {units.map((u, i) => <section key={u.id} className="card"><GroupHead group={u} eyebrow={`Bài khóa ${i + 1}, ${u.minutes} phút`} href={unitHref(u.id)} /><Steps unit={u} /></section>)}
        </>
      )}
    </Study>
  );
}

/** ZH-03. Một bài khóa: hội thoại và năm bước. */
export function TextUnitPage() {
  const { id } = useParams<{ id: string }>();
  return (
    <Study<TextUnitDetail> lang="zh" path={`/units/${id}`} key={id}>
      {(unit) => {
        const next = unit.steps.find((s) => s.state === "in_progress" || s.state === "open");
        return (
          <>
            <title>{`${unit.titleVi} | Tiếng Trung | LangLoop`}</title>
            <h1>{unit.titleVi}</h1>
            <div className="columns">
              <section className="card">
                <GroupHead group={{ ...unit, titleVi: "Năm bước" }} eyebrow={`${unit.minutes} phút`} />
                <ul className="rows">{unit.steps.map((s, i) => <UnitRow key={s.id} unit={s} href={stepHref(unit.id, s.id)} kind={`Bước ${i + 1}`} />)}</ul>
                {next && <Link className="button wide-button" href={stepHref(unit.id, next.id)}>{next.state === "in_progress" ? "Học tiếp" : "Bắt đầu"}: {next.titleVi}</Link>}
              </section>
              <section className="card"><h2>Hội thoại</h2><Dialogue lines={unit.dialogue} /></section>
            </div>
          </>
        );
      }}
    </Study>
  );
}
