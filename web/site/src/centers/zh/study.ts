import type { Example, Group, Lesson, Mistake, Progress, Unit } from "../../study/types";

export type StepType = "listen" | "words" | "patterns" | "hanzi" | "retell" | "level_test";
export interface Step extends Unit { type: StepType }
export interface TextUnit extends Group { minutes: number; steps: Step[] }
export interface Line { speaker: string; text: string; pinyin: string; vi: string; audio: string }
export interface ChineseRoadmap {
  level: string; progress: Progress; next: (Step & { textUnitId: string; textUnitTitleVi: string; number: number }) | null; units: TextUnit[];
}
export interface TextUnitDetail extends TextUnit { dialogue: Line[] }
export interface ChineseStep extends Lesson {
  type: StepType; textUnitId: string; textUnitTitleVi: string; dialogue: Line[];
  vocab: { id: string; simplified: string; pinyin: string; hanViet: string; pos: string; vi: string; audio: string; examples: Example[] }[];
  grammar: { id: string; pattern: string; wordOrder: string[]; contrastVi: string; explanationVi: string; examples: Example[]; mistakes: Mistake[] }[];
  hanzi: { id: string; simplified: string; pinyin: string; hanViet: string; vi: string; radical: string; strokeCount: number; mnemonicVi: string; writable: boolean }[];
}

export const unitHref = (id: string) => `/zh/units/${id}`;
export const stepHref = (unit: string, step: string) => `/zh/units/${unit}/steps/${step}`;
