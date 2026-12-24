import type { Answer, Given, Question, QuestionType } from "./types";

/** Người học tự đánh giá các câu này, nên chúng không tính vào điểm. */
export const selfAssessed = (type: QuestionType) => type === "speak" || type === "write_hanzi";

/** Bỏ qua khác biệt không liên quan tới kiến thức: chữ hoa, khoảng trắng, dấu câu cuối, kiểu dấu nháy. */
const normalize = (s: string) =>
  s.replaceAll("’", "'").normalize("NFC").toLowerCase().trim().replace(/\s+/g, " ").replace(/[.!?。！？…]+$/, "").trim();

const same = (a: string[] = [], b: string[] = []) => a.length === b.length && a.every((v, i) => v === b[i]);

/** Chấm để phản hồi ngay. Máy chủ chấm lại bằng cùng luật, xem grading_cases.json ở backend. null là câu tự đánh giá. */
export function grade(type: QuestionType, key: Answer, given: Answer): boolean | null {
  switch (type) {
    case "choice": case "tone": return given.choice === key.choice;
    case "fill": {
      const text = normalize(given.text ?? "");
      return text !== "" && (key.accept ?? []).some((a) => normalize(a) === text);
    }
    case "match": {
      const want = key.pairs ?? {}, got = given.pairs ?? {};
      return Object.keys(want).length === Object.keys(got).length && Object.entries(want).every(([l, r]) => got[l] === r);
    }
    case "order": return same(given.order, key.order);
    default: return null;
  }
}

export interface Score { correct: number; total: number; passed: boolean; wrong: Question[] }

/** Điểm của một lượt. Bài có phần kiểm tra thì chỉ phần đó tính điểm, vì phần luyện có gợi ý. */
export function score(questions: Question[], answers: Record<string, Given>, passRatio: number): Score {
  const hasQuiz = questions.some((q) => q.stage !== "practice");
  const counted = questions.filter((q) => !selfAssessed(q.type) && (!hasQuiz || q.stage !== "practice"));
  const right = (q: Question) => { const g = answers[q.id]; return !!g && grade(q.type, q.answer, g.answer) === true; };
  const correct = counted.filter(right).length;
  const ratio = counted.length === 0 ? 1 : correct / counted.length;
  return { correct, total: counted.length, passed: counted.every((q) => answers[q.id]) && ratio >= passRatio, wrong: counted.filter((q) => !right(q)) };
}
