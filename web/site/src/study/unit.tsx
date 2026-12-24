import { Check, ChevronRight, Lock, Play } from "lucide-react";
import Link from "next/link";
import type { ReactNode } from "react";
import type { Group, Progress, State, Unit } from "./types";

const states: Record<State, string> = { locked: "Còn khóa", open: "Chưa học", in_progress: "Đang học dở", completed: "Đã xong" };

export function DraftTag({ draft }: { draft: boolean }) {
  return draft ? <span className="tag draft">Bản nháp</span> : null;
}

export const percent = ({ done, total }: Progress) => (total === 0 ? 0 : Math.round((done / total) * 100));

export function ProgressBar({ progress, label }: { progress: Progress; label: string }) {
  return (
    <div className="progress-line">
      <progress value={progress.done} max={progress.total || 1} aria-label={label} />
      <small>{progress.done}/{progress.total}</small>
    </div>
  );
}

/** Một bài trong danh sách. Bài khóa nói rõ cần học gì trước. */
export function UnitRow({ unit, href, kind }: { unit: Unit; href: string; kind: ReactNode }) {
  const locked = unit.state === "locked";
  const body = (
    <>
      <span className="unit-state" data-state={unit.state} aria-hidden>{locked ? <Lock size={18} /> : unit.state === "completed" ? <Check size={20} /> : <Play size={18} />}</span>
      <span>
        <b>{unit.titleVi}</b> <DraftTag draft={unit.draft} />
        <small className="muted">{kind}, {unit.minutes} phút. {states[unit.state]}</small>
        {locked && <small className="muted">Cần học xong: {unit.requires.map((r) => r.titleVi).join(", ")}</small>}
      </span>
      {!locked && <ChevronRight aria-hidden />}
    </>
  );
  return <li>{locked ? <div className="row unit" aria-disabled="true">{body}</div> : <Link className="row unit" href={href}>{body}</Link>}</li>;
}

/** Đầu thẻ của một chương, chặng hoặc bài khóa. */
export function GroupHead({ group, eyebrow, href }: { group: Group; eyebrow: string; href?: string }) {
  return (
    <div className="group-head">
      <p className="muted">{eyebrow}</p>
      <h2>{href ? <Link href={href}>{group.titleVi}</Link> : group.titleVi} <DraftTag draft={group.draft} /></h2>
      <p>{group.introVi}</p>
      {group.progress.total > 0 && <ProgressBar progress={group.progress} label={`Tiến độ ${group.titleVi}`} />}
    </div>
  );
}
