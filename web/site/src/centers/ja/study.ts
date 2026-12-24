import type { Example, Group, Lesson, Mistake, Progress, Unit } from "../../study/types";

export type Track = "script" | "vocabulary" | "grammar" | "skill" | "level_test";
export interface JapaneseUnit extends Unit { track: Track }
export interface JapaneseRoadmap {
  level: string; progress: Progress; next: (JapaneseUnit & { stageTitleVi: string }) | null; stages: (Group & { kana: boolean; lessons: JapaneseUnit[] })[];
}
export interface JapaneseLesson extends Lesson {
  kana: { id: string; script: "hiragana" | "katakana"; symbol: string; romaji: string; mnemonicVi: string; audio: string }[];
  kanji: { id: string; symbol: string; vi: string; hanViet: string; radical: string; strokeCount: number; on: string[]; kun: string[] }[];
  vocab: { id: string; written: string; kana: string; pos: string; pitchAccent: number | null; hanViet: string; vi: string; audio: string; examples: Example[] }[];
  grammar: { id: string; pattern: string; vi: string; connection: string[]; politeness: keyof typeof politeness; explanationVi: string; examples: Example[]; mistakes: Mistake[] }[];
}

export const tracks: Record<Track, string> = {
  script: "Chữ viết", vocabulary: "Từ vựng", grammar: "Ngữ pháp", skill: "Kỹ năng", level_test: "Kiểm tra cuối cấp",
};
export const politeness = { plain: "Thân mật", polite: "Lịch sự", honorific: "Tôn kính", humble: "Khiêm nhường" };
export const lessonHref = (id: string) => `/ja/lessons/${id}`;
