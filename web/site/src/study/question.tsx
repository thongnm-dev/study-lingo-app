"use client";
import { Check, X } from "lucide-react";
import { useEffect, useRef, useState, type FormEvent, type ReactNode } from "react";
import { useSession } from "../account/session";
import { grade, selfAssessed } from "./grade";
import { chime, Listen } from "./sound";
import type { Render } from "./text";
import type { Answer, Prompt, Question } from "./types";

interface Props {
  question: Question; render: Render;
  /** Câu trả lời đã chốt từ lần trước, nếu quay lại câu này. */
  given?: Answer;
  onAnswer: (answer: Answer) => void; onNext: () => void;
}

/** Một câu hỏi: trả lời, xem đúng sai và giải thích, rồi đi tiếp. Phím 1 đến 9 chọn đáp án, Enter để kiểm tra và tiếp tục. */
export function QuestionCard({ question: q, render, given, onAnswer, onNext }: Props) {
  const { soundEffects } = useSession().user.settings;
  const [draft, setDraft] = useState<Answer | null>(given ?? null);
  const [hint, setHint] = useState(false);
  const next = useRef<HTMLButtonElement>(null);
  const checked = given !== undefined;
  const correct = checked ? grade(q.type, q.answer, given) : null;
  useEffect(() => { if (checked) next.current?.focus(); }, [checked]);

  if (selfAssessed(q.type)) return <SelfAssessed question={q} render={render} onDone={(answer) => { onAnswer(answer); onNext(); }} />;
  const submit = (event: FormEvent) => {
    event.preventDefault();
    if (checked) return onNext();
    if (!draft) return;
    if (soundEffects) chime(grade(q.type, q.answer, draft) === true);
    onAnswer(draft);
  };
  const Input = inputs[q.type as keyof typeof inputs];
  return (
    <form className="question" onSubmit={submit}>
      <Ask prompt={q.prompt} render={render} blank={q.type === "fill"} />
      <Input question={q} render={render} value={draft} disabled={checked} onChange={setDraft} />
      {!checked && q.prompt.hintVi && (hint
        ? <p className="hint" role="status"><b>Gợi ý:</b> {render(q.prompt.hintVi)}</p>
        : <button type="button" className="link hint-button" onClick={() => setHint(true)}>Xem gợi ý</button>)}
      <div className="answer-bar" data-result={checked ? (correct ? "right" : "wrong") : undefined}>
        <div role="status">
          {checked && <Verdict question={q} correct={correct === true} render={render} />}
        </div>
        <button ref={next} className="button wide-button" disabled={!checked && !draft}>{checked ? "Tiếp tục" : "Kiểm tra"}</button>
      </div>
    </form>
  );
}

function Ask({ prompt, render, blank }: { prompt: Prompt; render: Render; blank?: boolean }) {
  return (
    <>
      <h1 className="ask">{render(prompt.promptVi)}</h1>
      {prompt.audio && (prompt.audio.src
        ? <Listen big auto src={prompt.audio.src} label="Nghe" />
        : <div className="transcript"><p className="sentence">{render(prompt.audio.text)}</p><small className="muted">Chưa có bản thu, bạn đọc tạm lời thoại.</small></div>)}
      {prompt.text && !blank && prompt.text !== prompt.audio?.text && <p className="sentence">{gap(prompt.text, render)}</p>}
    </>
  );
}

/** Thay ____ bằng ô trống nhìn rõ. */
const gap = (text: string, render: Render, fill: ReactNode = <span className="gap" role="img" aria-label="chỗ trống" />) => {
  const [before = "", after] = text.split("____");
  return after === undefined ? render(text) : <>{render(before)}{fill}{render(after)}</>;
};

/** Phần sửa bài: đáp án đúng khi làm sai, và giải thích. */
export function Verdict({ question: q, correct, render }: { question: Question; correct: boolean; render: Render }) {
  return (
    <>
      <p className="verdict">{correct ? <Check aria-hidden /> : <X aria-hidden />}{correct ? "Đúng rồi" : "Chưa đúng"}</p>
      {!correct && <p><b>Đáp án:</b> {key(q, render)}</p>}
      <p>{render(q.explainVi)}</p>
    </>
  );
}
function key(q: Question, render: Render): ReactNode {
  const { choice, accept, order, pairs } = q.answer;
  if (pairs) return <span className="pairs-key">{Object.entries(pairs).map(([l, r]) => <span key={l}>{render(l)} = {render(r)}</span>)}</span>;
  if (q.type === "tone") return `Thanh ${choice}`;
  return render(choice ?? accept?.[0] ?? order?.join(/[a-z]/i.test(order.join("")) ? " " : "") ?? "");
}

interface InputProps { question: Question; render: Render; value: Answer | null; disabled: boolean; onChange: (value: Answer | null) => void }

function Choice({ question: q, render, value, disabled, onChange }: InputProps) {
  const options = q.prompt.options ?? [];
  const group = useRef<HTMLFieldSetElement>(null);
  useEffect(() => {
    if (disabled) return;
    const pick = (event: KeyboardEvent) => {
      const option = options[Number(event.key) - 1];
      if (option !== undefined && !event.metaKey && !event.ctrlKey && !event.altKey) {
        // Đưa con trỏ vào ô vừa chọn để Enter gửi được biểu mẫu.
        group.current?.querySelectorAll("input")[Number(event.key) - 1]?.focus();
        onChange({ choice: option });
      }
    };
    document.addEventListener("keydown", pick);
    return () => document.removeEventListener("keydown", pick);
  }, [q.id, disabled]);
  return (
    <fieldset ref={group} className="options" data-tone={q.type === "tone" || undefined} disabled={disabled}>
      <legend className="sr-only">Chọn một đáp án</legend>
      {options.map((o) => (
        <label key={o} data-mark={disabled ? (o === q.answer.choice ? "right" : o === value?.choice ? "wrong" : undefined) : undefined}>
          <input type="radio" name={q.id} value={o} checked={value?.choice === o} onChange={() => onChange({ choice: o })} />
          <span>{q.type === "tone" ? `Thanh ${o}` : render(o)}</span>
        </label>
      ))}
    </fieldset>
  );
}

function Fill({ question: q, render, value, disabled, onChange }: InputProps) {
  return (
    <p className="sentence">
      {gap(q.prompt.text ?? "", render,
        <input className="gap-input" aria-label="Điền vào chỗ trống" autoFocus autoComplete="off" autoCapitalize="none" autoCorrect="off" spellCheck={false}
          readOnly={disabled} value={value?.text ?? ""} onChange={(e) => onChange(e.target.value.trim() ? { text: e.target.value } : null)} />)}
    </p>
  );
}

/** Chạm một vế trái rồi một vế phải. Chạm lại cặp đã nối để gỡ. Đủ cặp mới kiểm tra được. */
function Match({ question: q, render, value, disabled, onChange }: InputProps) {
  const { left = [], right = [] } = q.prompt;
  const [pairs, setPairs] = useState<Record<string, string>>(value?.pairs ?? {});
  const [active, setActive] = useState<string | null>(null);
  const update = (next: Record<string, string>) => { setPairs(next); setActive(null); onChange(Object.keys(next).length === left.length ? { pairs: next } : null); };
  const without = (l: string) => Object.fromEntries(Object.entries(pairs).filter(([k]) => k !== l));
  const owner = (r: string) => left.find((l) => pairs[l] === r);
  const number = (l: string | undefined) => (l !== undefined && l in pairs ? left.indexOf(l) + 1 : null);
  const mark = (l: string | undefined) => (disabled && l !== undefined ? (q.answer.pairs?.[l] === pairs[l] ? "right" : "wrong") : undefined);
  return (
    <div className="match" role="group" aria-label="Nối hai cột">
      <ul>{left.map((l) => (
        <li key={l}><button type="button" className="token" disabled={disabled} aria-pressed={active === l} data-mark={mark(l)} onClick={() => (l in pairs ? update(without(l)) : setActive(active === l ? null : l))}>
          {number(l) && <b className="pair-number">{number(l)}</b>}{render(l)}</button></li>))}</ul>
      <ul>{right.map((r) => {
        const l = owner(r);
        return (
          <li key={r}><button type="button" className="token" disabled={disabled || (!l && !active)} data-mark={mark(l)} onClick={() => (l !== undefined ? update(without(l)) : active && update({ ...pairs, [active]: r }))}>
            {number(l) && <b className="pair-number">{number(l)}</b>}{render(r)}</button></li>);
      })}</ul>
      {!disabled && <p className="muted">{active ? "Giờ chọn nghĩa ở cột bên phải." : "Chọn một ô ở cột bên trái trước."}</p>}
    </div>
  );
}

/** Chạm thẻ để đưa lên câu, chạm lại để bỏ xuống. Thẻ có thể trùng chữ nên theo vị trí, không theo chữ. */
function Order({ question: q, render, value, disabled, onChange }: InputProps) {
  const tokens = q.prompt.tokens ?? [];
  const [picked, setPicked] = useState<number[]>(() => {
    const used: number[] = [];
    for (const word of value?.order ?? []) used.push(tokens.findIndex((t, i) => t === word && !used.includes(i)));
    return used;
  });
  const update = (next: number[]) => { setPicked(next); onChange(next.length === tokens.length ? { order: next.map((i) => tokens[i]!) } : null); };
  return (
    <div className="order">
      <ul className="line" aria-label="Câu của bạn">{picked.map((i) => <li key={i}><button type="button" className="token" disabled={disabled} onClick={() => update(picked.filter((p) => p !== i))}>{render(tokens[i]!)}</button></li>)}</ul>
      <ul className="bank" aria-label="Thẻ còn lại">{tokens.map((t, i) => <li key={i}><button type="button" className="token" disabled={disabled || picked.includes(i)} onClick={() => update([...picked, i])}>{render(t)}</button></li>)}</ul>
    </div>
  );
}

const inputs = { choice: Choice, tone: Choice, fill: Fill, match: Match, order: Order };

/** Câu nói và câu viết chữ: người học tự so với mẫu. Ghi âm và chấm nét làm ở đợt sau. */
function SelfAssessed({ question: q, render, onDone }: { question: Question; render: Render; onDone: (answer: Answer) => void }) {
  const writing = q.type === "write_hanzi";
  const [shown, setShown] = useState(!writing);
  return (
    <div className="question">
      <h1 className="ask">{render(q.prompt.promptVi)}</h1>
      {!writing && q.prompt.text && <p className="sentence">{render(q.prompt.text)}</p>}
      {q.prompt.audio && (q.prompt.audio.src ? <Listen big auto src={q.prompt.audio.src} label="Nghe mẫu" /> : <small className="muted">Chưa có bản thu mẫu.</small>)}
      {writing && (shown ? <p className="big-glyph">{render(q.prompt.hanzi ?? "")}</p> : <p>Viết chữ này ra giấy trước, rồi mở mẫu để so.</p>)}
      {q.prompt.checkVi && <><p><b>Nói to câu trên, rồi tự kiểm tra:</b></p><ul className="bullets">{q.prompt.checkVi.map((c) => <li key={c}>{render(c)}</li>)}</ul></>}
      <div className="answer-bar">
        {shown ? (
          <div className="two-buttons">
            <button type="button" className="button secondary" onClick={() => onDone(writing ? { passed: false } : { selfRating: "again" })}>Cần luyện thêm</button>
            <button type="button" className="button" onClick={() => onDone(writing ? { passed: true } : { selfRating: "ok" })}>{writing ? "Tôi viết đúng" : "Tôi nói được"}</button>
          </div>
        ) : <button type="button" className="button wide-button" onClick={() => setShown(true)}>Xem chữ mẫu</button>}
      </div>
    </div>
  );
}
