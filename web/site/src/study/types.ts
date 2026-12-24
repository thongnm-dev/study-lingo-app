import type { Lang } from "../centers/languages";

export type State = "locked" | "open" | "in_progress" | "completed";

/** Phần chung của một bài trên lộ trình. requires chỉ gồm các bài còn thiếu. */
export interface Unit { id: string; titleVi: string; introVi: string; minutes: number; draft: boolean; state: State; requires: { id: string; titleVi: string }[] }
export interface Progress { done: number; total: number }
/** Phần chung của một chương, chặng hoặc bài khóa. */
export interface Group { id: string; titleVi: string; introVi: string; draft: boolean; progress: Progress }

export type QuestionType = "choice" | "tone" | "fill" | "match" | "order" | "speak" | "write_hanzi";
export interface Prompt {
  promptVi: string; text?: string; audio?: { text: string; src: string }; options?: string[]; left?: string[]; right?: string[];
  tokens?: string[]; hanzi?: string; checkVi?: string[]; hintVi?: string;
}
/** Đáp án và câu trả lời dùng chung một dạng, tùy loại câu mà có trường khác nhau. */
export interface Answer {
  choice?: string; text?: string; accept?: string[]; pairs?: Record<string, string>; order?: string[]; selfRating?: "ok" | "again"; passed?: boolean;
}
export interface Question { id: string; stage: "practice" | "quiz" | "level_test"; skill: string; type: QuestionType; prompt: Prompt; answer: Answer; explainVi: string }

/** Câu trả lời đã chốt, kèm lúc trả lời. */
export interface Given { answer: Answer; at: string }
/** Chỗ đang học dở. step là mã bước, không phải số thứ tự, nên vẫn đúng khi bài thêm câu. App dùng cùng định dạng. */
export interface Position { step: string; startedAt: string; activeSeconds: number; answers: Record<string, Given> }

export interface Lesson extends Unit { passRatio: number; questions: Question[]; position: Position | null; savedAt: string | null; finishedAt: string | null }

export interface Example { text: string; pinyin?: string; vi: string; audio: string }
export interface Mistake { wrong: string; right: string; whyVi: string }

export interface Attempt {
  id: string; unitId: string; startedAt: string; completedAt: string; activeSeconds: number;
  answers: { questionVersionId: string; answer: Answer; answeredAt: string }[];
}
export interface Outgoing { lang: Lang; attempt: Attempt }
