import { readFileSync } from "node:fs";
import { describe, expect, it } from "vitest";
import { grade, score } from "./grade";
import type { Answer, Question, QuestionType } from "./types";

const file = new URL("../../../../backend/internal/modules/learning/domain/testdata/grading_cases.json", import.meta.url);
const cases = JSON.parse(readFileSync(file, "utf8")) as { name: string; type: QuestionType; key: Answer; answer: Answer; correct: boolean | null }[];

describe("chấm giống máy chủ", () => {
  it.each(cases)("$name", (c) => expect(grade(c.type, c.key, c.answer)).toBe(c.correct));
});

describe("điểm của một lượt", () => {
  const q = (id: string, stage: Question["stage"], type: QuestionType = "choice"): Question =>
    ({ id, stage, type, skill: "grammar", prompt: { promptVi: "" }, answer: { choice: "a" }, explainVi: "" });
  const say = (choice: string) => ({ answer: { choice }, at: "" });
  it("chỉ tính phần kiểm tra", () => {
    const questions = [q("p", "practice"), q("1", "quiz"), q("2", "quiz")];
    expect(score(questions, { p: say("b"), 1: say("a"), 2: say("b") }, 0.8)).toMatchObject({ correct: 1, total: 2, passed: false });
    expect(score(questions, { p: say("b"), 1: say("a"), 2: say("a") }, 0.8)).toMatchObject({ correct: 2, total: 2, passed: true });
  });
  it("bỏ trống thì chưa xong, kể cả bài không cần đạt điểm", () => expect(score([q("p", "practice")], {}, 0).passed).toBe(false));
  it("câu nói không tính điểm", () => expect(score([q("s", "practice", "speak")], {}, 0.8)).toMatchObject({ total: 0, passed: true }));
});
