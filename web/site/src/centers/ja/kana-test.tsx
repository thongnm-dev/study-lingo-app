"use client";
import Link from "next/link";
import { useRouter } from "next/navigation";
import { useState } from "react";
import { ApiError, call } from "../../account/api";
import { useSession } from "../../account/session";
import { Study } from "../../study/load";
import { PlayerHead } from "../../study/player";
import { Mascot } from "../../ui/state";
import { scriptNames } from "./script";
import type { Script } from "./study";

interface Question { itemId: string; script: Script; symbol: string; options: string[] }
interface Result { passed: boolean; correct: number; total: number }

/** "Tôi đã biết Kana". Đạt thì bỏ qua chặng Kana, máy chủ chấm. */
export function KanaTest() {
  const [round, setRound] = useState(0);
  return <Study<{ questions: Question[] }> lang="ja" path="/kana-test" key={round}>{({ questions }) => <Test questions={questions} onAgain={() => setRound(round + 1)} />}</Study>;
}

function Test({ questions, onAgain }: { questions: Question[]; onAgain: () => void }) {
  const { saveEnrollment } = useSession();
  const router = useRouter();
  const [id] = useState(() => crypto.randomUUID());
  const [started, setStarted] = useState(false);
  const [answers, setAnswers] = useState<string[]>([]);
  const [result, setResult] = useState<Result | null>(null);
  const [error, setError] = useState("");
  const send = (all: string[]) => {
    setError("");
    call<Result>("POST", "/ja/kana-test", { id, answers: questions.map((q, i) => ({ itemId: q.itemId, romaji: all[i] })) })
      .then((r) => { setResult(r); if (r.passed) saveEnrollment("ja", { knowsKana: true }).catch(() => {}); }, (e: unknown) => setError(e instanceof ApiError ? e.message : "Có lỗi xảy ra. Bạn thử lại nhé."));
  };
  const answer = (o: string) => {
    const all = [...answers, o];
    setAnswers(all);
    if (all.length === questions.length) send(all);
  };
  const q = questions[answers.length];
  return (
    <div className="player" data-center="ja">
      <title>Kiểm tra Kana | LangLoop</title>
      {started && q && <PlayerHead index={answers.length} total={questions.length} label="Tiến độ bài kiểm tra" onLeave={() => router.push("/ja/writing")} />}
      <main className="stage" key={answers.length}>
        {!started ? (
          <>
            <div className="intro"><span className="halo"><Mascot lang="ja" size={150} /></span><h1>Bạn đã biết Kana?</h1><p>Đọc {questions.length} chữ, nửa Hiragana, nửa Katakana. Đúng từ 18 chữ là bỏ qua được chặng Kana. Chưa đạt cũng không sao, bạn học từ hàng đầu tiên.</p></div>
            <div className="answer-bar stack"><button type="button" className="button wide-button" onClick={() => setStarted(true)}>Làm bài</button><Link className="button text wide-button" href="/ja/writing">Để sau</Link></div>
          </>
        ) : q ? (
          <>
            <div className="flashcard"><p className="stage-name">{scriptNames[q.script]}</p><p lang="ja" className="big-glyph">{q.symbol}</p><h1 className="ask">Đọc là gì?</h1></div>
            <div className="answer-bar stack">
              <div className="reading-options" role="group" aria-label="Các lựa chọn">{q.options.map((o) => <button key={o} type="button" className="token" onClick={() => answer(o)}>{o}</button>)}</div>
              <button type="button" className="button text wide-button" onClick={() => answer("")}>Tôi không biết chữ này</button>
            </div>
          </>
        ) : result ? (
          <>
            <div className="intro">
              <span className={result.passed ? "halo cheer" : "halo"}><Mascot lang="ja" size={150} /></span>
              <h1>{result.passed ? "Bạn đọc tốt Kana rồi!" : "Mình học Kana thêm một chút nhé"}</h1>
              <p className="result-score">Đúng {result.correct}/{result.total}</p>
              <p>{result.passed ? "Chặng Kana đã được tính là xong. Các chữ cơ bản sẽ vào lịch ôn dần trong bốn tuần để bạn không quên." : "Bạn cần đúng từ 18 chữ để bỏ qua chặng Kana. Lần sau đề sẽ khác."}</p>
            </div>
            <div className="answer-bar stack">
              <Link className="button wide-button" href={result.passed ? "/ja" : "/ja/hiragana"}>{result.passed ? "Học tiếp" : "Mở bảng Hiragana"}</Link>
              {!result.passed && <button type="button" className="button text wide-button" onClick={onAgain}>Làm lại với đề khác</button>}
            </div>
          </>
        ) : error ? (
          <div className="card empty" role="alert"><h2>Chưa gửi được bài</h2><p>{error}</p><button type="button" className="button secondary" onClick={() => send(answers)}>Gửi lại</button></div>
        ) : <p className="loading" role="status">Đang chấm…</p>}
      </main>
    </div>
  );
}
