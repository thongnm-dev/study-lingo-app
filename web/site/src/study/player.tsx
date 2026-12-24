"use client";
import { X } from "lucide-react";
import Link from "next/link";
import { useRouter } from "next/navigation";
import { useEffect, useRef, useState, type ReactNode } from "react";
import { call } from "../account/api";
import { useSession } from "../account/session";
import type { Lang } from "../centers/languages";
import { Mascot } from "../ui/state";
import { score, type Score } from "./grade";
import { QuestionCard, Verdict } from "./question";
import { stopSound } from "./sound";
import { clearDraft, enqueue, flush, loadDraft, pending, resumeFrom, saveDraft } from "./store";
import type { Render } from "./text";
import type { Answer, Lesson, Position } from "./types";

/** Một thẻ kiến thức. id là mã mục học, dùng để nhớ chỗ đang học. */
export interface Card { id: string; view: ReactNode }

interface Props { lang: Lang; lesson: Lesson; cards: Card[]; render: Render; back: string;
  /** Công cụ riêng của ngôn ngữ, ví dụ bật tắt furigana. */
  tools?: ReactNode;
  /** Hỏi máy chủ bài nên học tiếp sau khi hoàn thành. */
  finish: () => Promise<{ href: string; label: string } | null>;
  /** Việc nên làm thêm khi học xong bài, ví dụ luyện viết chữ. */
  more?: { href: string; label: string } }

const maxGap = 120_000;
const fresh = (step = "intro"): Position => ({ step, startedAt: new Date().toISOString(), activeSeconds: 0, answers: {} });

/** Khung học chung: lời dẫn, thẻ kiến thức, luyện tập, kiểm tra, kết quả. Thẻ kiến thức do từng ngôn ngữ tự vẽ. */
export function Player({ lang, lesson, cards, render, back, tools, finish, more }: Props) {
  const { user } = useSession();
  const router = useRouter();
  const quiz = lesson.questions.find((q) => q.stage !== "practice");
  const steps = ["intro", ...cards.map((c) => c.id), ...lesson.questions.flatMap((q) => (q === quiz ? ["quiz", q.id] : [q.id]))];
  const [position, setPosition] = useState<Position>(() => {
    const draft = resumeFrom(loadDraft(user.id, lesson.id), lesson);
    // Bài đã sửa và bước cũ không còn thì học lại từ đầu, vẫn giữ các câu đã trả lời.
    return draft ? { ...draft.position, step: steps.includes(draft.position.step) ? draft.position.step : "intro" } : fresh();
  });
  const [result, setResult] = useState<Score | null>(null);
  const [start] = useState(position.step);
  const last = useRef(Date.now());
  const exit = useRef<HTMLDialogElement>(null);
  const stage = useRef<HTMLDivElement>(null);
  const index = steps.indexOf(position.step);

  const save = (next: Position, keepalive = false) => {
    const savedAt = new Date().toISOString();
    saveDraft(user.id, lesson.id, { position: next, savedAt });
    // Máy chủ chỉ giữ bản mới nhất, nên gửi lỗi thì lần sau gửi bù.
    call("PUT", `/${lang}/units/${lesson.id}/position`, { position: next, savedAt }, keepalive).catch(() => {});
  };
  /** Cộng thời gian học thật. Bỏ máy đó quá lâu thì chỉ tính tối đa hai phút. */
  const tick = (next: Position): Position => {
    const now = Date.now();
    const spent = Math.min(now - last.current, maxGap) / 1000;
    last.current = now;
    return { ...next, activeSeconds: Math.round(next.activeSeconds + spent) };
  };
  const move = (next: Position) => { const timed = tick(next); setPosition(timed); save(timed); };

  const current = useRef(position);
  current.current = position;
  useEffect(() => {
    const hide = () => { if (document.visibilityState === "hidden" && !finished.current && current.current.step !== "intro") save(current.current, true); };
    document.addEventListener("visibilitychange", hide);
    return () => { document.removeEventListener("visibilitychange", hide); stopSound(); };
  }, []);
  const finished = useRef(false);
  useEffect(() => {
    window.scrollTo(0, 0);
    // Nút hoặc ô nhập của bước mới đã tự nhận con trỏ thì giữ nguyên.
    if (!stage.current?.contains(document.activeElement)) stage.current?.focus({ preventScroll: true });
  }, [position.step, result]);

  const next = () => {
    // Đọc từ ref vì câu tự đánh giá vừa trả lời vừa đi tiếp trong cùng một lần bấm.
    const now = current.current;
    if (index + 1 < steps.length) return move({ ...now, step: steps[index + 1]! });
    const done = tick(now);
    finished.current = true;
    const completedAt = new Date().toISOString();
    const known = new Set(lesson.questions.map((q) => q.id));
    enqueue(user.id, {
      lang,
      attempt: {
        id: crypto.randomUUID(), unitId: lesson.id, startedAt: done.startedAt, completedAt, activeSeconds: done.activeSeconds,
        answers: Object.entries(done.answers).filter(([id]) => known.has(id)).map(([id, g]) => ({ questionVersionId: id, answer: g.answer, answeredAt: g.at })),
      },
    });
    clearDraft(user.id, lesson.id);
    setResult(score(lesson.questions, done.answers, lesson.passRatio));
  };
  const answer = (id: string, given: Answer) => {
    const updated = tick({ ...current.current, answers: { ...current.current.answers, [id]: { answer: given, at: new Date().toISOString() } } });
    current.current = updated;
    setPosition(updated);
    save(updated);
  };
  const retry = () => {
    finished.current = false;
    last.current = Date.now();
    setResult(null);
    setPosition(fresh("quiz"));
  };

  if (result) return <div className="player" data-center={lang} ref={stage} tabIndex={-1}><Summary lang={lang} lesson={lesson} result={result} answers={position.answers} render={render} back={back} finish={finish} more={more} onRetry={retry} /></div>;

  const question = lesson.questions.find((q) => q.id === position.step);
  const card = cards.find((c) => c.id === position.step);
  const leave = () => (position.step === "intro" ? router.push(back) : exit.current?.showModal());
  return (
    <div className="player" data-center={lang}>
      <title>{`${lesson.titleVi} | LangLoop`}</title>
      <PlayerHead index={index} total={steps.length} label="Tiến độ bài" onLeave={leave} />
      <main className="stage" ref={stage} tabIndex={-1} key={position.step}>
        {(lesson.draft || tools) && <div className="stage-top">{lesson.draft && <p className="tag draft">Bản nháp, chưa có giáo viên duyệt</p>}{tools}</div>}
        {question && (
          <>
            <p className="stage-name">{question.stage === "practice" ? "Luyện tập" : "Kiểm tra"}</p>
            <QuestionCard question={question} render={render} given={position.answers[question.id]?.answer} onAnswer={(a) => answer(question.id, a)} onNext={next} />
          </>
        )}
        {card && <><div className="lesson-card">{card.view}</div><Forward onClick={next} /></>}
        {position.step === "intro" && (
          <>
            <div className="intro"><span className="halo"><Mascot lang={lang} size={150} /></span><h1>{lesson.titleVi}</h1><p>{render(lesson.introVi)}</p><p className="muted">Khoảng {lesson.minutes} phút</p></div>
            <Forward onClick={next}>Bắt đầu</Forward>
          </>
        )}
        {position.step === "quiz" && (
          <>
            <div className="intro"><span className="halo"><Mascot lang={lang} size={150} /></span><h1>Kiểm tra cuối bài</h1><p>Phần này không có gợi ý. Đúng từ {Math.round(lesson.passRatio * 100)}% là hoàn thành bài.</p></div>
            <Forward onClick={next}>Làm bài</Forward>
          </>
        )}
        {start !== "intro" && position.step === start && <p role="status" className="muted">Tiếp tục từ chỗ bạn dừng lần trước.</p>}
      </main>
      <dialog ref={exit} className="dialog" aria-labelledby="thoat">
        <h2 id="thoat">Thoát bài học?</h2>
        <p>Chỗ đang học đã được lưu. Lần sau bạn học tiếp từ đây.</p>
        <div className="two-buttons">
          <button type="button" className="button secondary" onClick={() => router.push(back)}>Thoát</button>
          <button type="button" className="button" autoFocus onClick={() => exit.current?.close()}>Học tiếp</button>
        </div>
      </dialog>
    </div>
  );
}

/** Đầu màn học: nút thoát, thanh tiến độ và số bước. */
export function PlayerHead({ index, total, label, onLeave }: { index: number; total: number; label: string; onLeave: () => void }) {
  return (
    <header className="player-head">
      <button type="button" className="icon-button" aria-label="Thoát bài" onClick={onLeave}><X aria-hidden /></button>
      <progress value={index} max={total} aria-label={label}>{Math.round((index / total) * 100)}%</progress>
      <span className="muted" aria-hidden>{Math.min(index + 1, total)}/{total}</span>
    </header>
  );
}

function Forward({ onClick, children = "Tiếp tục" }: { onClick: () => void; children?: ReactNode }) {
  return <div className="answer-bar"><button type="button" className="button wide-button" autoFocus onClick={onClick}>{children}</button></div>;
}

type SummaryProps = Pick<Props, "lang" | "lesson" | "render" | "back" | "finish" | "more"> & { result: Score; answers: Position["answers"]; onRetry: () => void };

/** GM-07. Chỉ hiện kết quả thật. XP và chuỗi ngày thêm vào khi có phần thưởng. */
function Summary({ lang, lesson, result, answers, render, back, finish, more, onRetry }: SummaryProps) {
  const { user } = useSession();
  const [saved, setSaved] = useState<"sending" | "saved" | "waiting">("sending");
  const [following, setFollowing] = useState<{ href: string; label: string } | null>(null);
  const [review, setReview] = useState(false);
  const { correct, total, passed, wrong } = result;
  useEffect(() => {
    const send = () => void flush(user.id).then(async () => {
      if (pending(user.id).length > 0) return setSaved("waiting");
      setSaved("saved");
      if (passed) setFollowing(await finish().catch(() => null));
    });
    send();
    window.addEventListener("online", send);
    return () => window.removeEventListener("online", send);
  }, []);
  return (
    <main className="stage summary">
      <title>{passed ? "Hoàn thành bài | LangLoop" : "Kết quả bài học | LangLoop"}</title>
      <div className="intro">
        <span className={passed ? "halo cheer" : "halo"}><Mascot lang={lang} size={150} /></span>
        <h1>{passed ? "Hoàn thành bài!" : "Sắp được rồi"}</h1>
        {total > 0 && <p className="result-score">Đúng {correct}/{total}</p>}
        {!passed && <p>Bạn cần đúng từ {Math.round(lesson.passRatio * 100)}% để hoàn thành bài. Xem lại câu sai rồi thử lại nhé.</p>}
        <p className="muted" role="status">{{ sending: "Đang lưu kết quả…", saved: "Đã lưu kết quả.", waiting: "Kết quả đã lưu trên máy này và sẽ được gửi khi có mạng." }[saved]}</p>
      </div>
      {wrong.length > 0 && (review ? (
        <ul className="wrong-list">
          {wrong.map((q) => (
            <li key={q.id} className="card">
              <h2>{render(q.prompt.promptVi)}</h2>
              {q.prompt.text && <p className="sentence">{render(q.prompt.text)}</p>}
              {answers[q.id] && <p className="muted">Bạn trả lời: {render(spoken(answers[q.id]!.answer))}</p>}
              <Verdict question={q} correct={false} render={render} />
            </li>
          ))}
        </ul>
      ) : <button type="button" className="link" onClick={() => setReview(true)}>Xem lại {wrong.length} câu sai</button>)}
      <div className="answer-bar stack">
        {passed
          ? <Link className="button wide-button" href={following?.href ?? back}>{following?.label ?? "Về lộ trình"}</Link>
          : <button type="button" className="button wide-button" onClick={onRetry}>Làm lại phần kiểm tra</button>}
        {passed && more && <Link className="button secondary wide-button" href={more.href}>{more.label}</Link>}
        {(!passed || following) && <Link className="button text wide-button" href={back}>Về lộ trình</Link>}
      </div>
    </main>
  );
}

const spoken = (a: Answer) => a.choice ?? a.text ?? a.order?.join(" ") ?? Object.entries(a.pairs ?? {}).map(([l, r]) => `${l} = ${r}`).join(", ");
