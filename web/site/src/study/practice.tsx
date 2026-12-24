"use client";
import Link from "next/link";
import { useParams, useRouter } from "next/navigation";
import { useEffect, useState } from "react";
import type { Lang } from "../centers/languages";
import { Empty, Mascot } from "../ui/state";
import { score } from "./grade";
import { saveItem } from "./library";
import { Study } from "./load";
import { PlayerHead } from "./player";
import { QuestionCard } from "./question";
import type { Render } from "./text";
import type { Given, LibraryItem, Question } from "./types";

type Point = LibraryItem & { questions: Question[] };
const passRatio = 0.8;

/** Luyện riêng một mẫu câu. Đạt thì mẫu vào lịch ôn. Tiến độ của bài trên lộ trình không đổi. */
export function PracticePage({ lang, render }: { lang: Lang; render: Render }) {
  const { id } = useParams<{ id: string }>();
  const [round, setRound] = useState(0);
  const back = `/${lang}/grammar/${id}`;
  return (
    <Study<Point> lang={lang} path={`/grammar/${id}`}>
      {(point) => (point.questions.length > 0
        ? <Practice key={round} lang={lang} point={point} render={render} back={back} onAgain={() => setRound(round + 1)} />
        : <Empty lang={lang} title="Chưa có câu luyện tập" action={<Link className="button secondary" href={back}>Về mẫu câu</Link>}>Câu luyện của mẫu này đang được soạn.</Empty>)}
    </Study>
  );
}

function Practice({ lang, point, render, back, onAgain }: { lang: Lang; point: Point; render: Render; back: string; onAgain: () => void }) {
  const router = useRouter();
  const [index, setIndex] = useState(0);
  const [answers, setAnswers] = useState<Record<string, Given>>({});
  const question = point.questions[index];
  return (
    <div className="player" data-center={lang}>
      <title>Luyện tập | LangLoop</title>
      <PlayerHead index={index} total={point.questions.length} label="Tiến độ luyện tập" onLeave={() => router.push(back)} />
      {question ? (
        <main className="stage" key={question.id}>
          <QuestionCard question={question} render={render} given={answers[question.id]?.answer} onNext={() => { setIndex(index + 1); window.scrollTo(0, 0); }}
            onAnswer={(answer) => setAnswers({ ...answers, [question.id]: { answer, at: new Date().toISOString() } })} />
        </main>
      ) : <Result lang={lang} point={point} answers={answers} back={back} onAgain={onAgain} />}
    </div>
  );
}

function Result({ lang, point, answers, back, onAgain }: { lang: Lang; point: Point; answers: Record<string, Given>; back: string; onAgain: () => void }) {
  // Mọi câu đều tính điểm, vì đây là phần luyện chứ không phải bài kiểm tra.
  const { correct, total, passed } = score(point.questions.map((q) => ({ ...q, stage: "practice" })), answers, passRatio);
  const [saved, setSaved] = useState<boolean | null>(null);
  useEffect(() => {
    if (passed && !point.card) saveItem(lang, point.id).then(() => setSaved(true), () => setSaved(false));
  }, []);
  return (
    <main className="stage summary">
      <div className="intro">
        <span className={passed ? "halo cheer" : "halo"}><Mascot lang={lang} size={150} /></span>
        <h1>{passed ? "Bạn nắm được mẫu này rồi!" : "Sắp được rồi"}</h1>
        {total > 0 && <p className="result-score">Đúng {correct}/{total}</p>}
        <p className="muted" role="status">
          {!passed ? "Xem lại cách dùng rồi luyện thêm một lượt nhé." : point.card ? "Mẫu này đã có trong lịch ôn." : saved === null ? "Đang đưa vào lịch ôn…" : saved ? "Mẫu này đã vào lịch ôn." : "Chưa đưa được vào lịch ôn. Bạn bấm Lưu để ôn ở trang mẫu câu nhé."}
        </p>
      </div>
      <div className="answer-bar stack">
        <Link className="button wide-button" href={back}>Về mẫu câu</Link>
        <button type="button" className="button text wide-button" onClick={onAgain}>Luyện lại</button>
      </div>
    </main>
  );
}
