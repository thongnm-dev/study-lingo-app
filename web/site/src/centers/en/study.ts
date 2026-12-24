import type { Example, Group, Lesson, Mistake, Progress, Unit } from "../../study/types";

export type LessonType = "vocabulary" | "grammar" | "listening" | "speaking" | "reading" | "writing" | "level_test";
export interface EnglishUnit extends Unit { type: LessonType }
export interface EnglishRoadmap {
  level: string; progress: Progress; next: (EnglishUnit & { chapterTitleVi: string }) | null; chapters: (Group & { lessons: EnglishUnit[] })[];
}
export interface EnglishLesson extends Lesson {
  vocab: { id: string; headword: string; pos: string; ipaUs: string; ipaUk: string; vi: string; audio: string; examples: Example[] }[];
  grammar: { id: string; titleVi: string; formula: string[]; usageVi: string; explanationVi: string; examples: Example[]; mistakes: Mistake[] }[];
}

export const kinds: Record<LessonType, string> = {
  vocabulary: "Từ vựng", grammar: "Ngữ pháp", listening: "Nghe", speaking: "Nói", reading: "Đọc", writing: "Viết", level_test: "Kiểm tra cuối cấp",
};
export const lessonHref = (id: string) => `/en/lessons/${id}`;
