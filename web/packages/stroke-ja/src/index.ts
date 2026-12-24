import { measure, type Stroke } from "@langloop/stroke-core";
import { criteriaFor, type Criteria } from "./criteria.ts";

export const SCORER_VERSION = "ja-0.1";

export type ShapeLevel = "tot" | "kha" | "chua-giong";
export type Issue =
  | { kind: "thieu-net"; template: number[] }
  | { kind: "thua-net"; written: number[] }
  | { kind: "sai-thu-tu"; written: number; template: number }
  | { kind: "sai-huong"; written: number; template: number }
  | { kind: "chua-giong"; written: number; template: number }
  | { kind: "giong-chu-khac"; char: string }
  | { kind: "lech-vi-tri"; written: number; template: number };

/** Mẫu của các chữ dễ nhầm với chữ đang viết. */
export type Rivals = Record<string, Stroke[]>;

export interface Result {
  /** "lech-vi-tri" chỉ là lời khuyên, không làm chữ chưa đạt. */
  accepted: boolean;
  issues: Issue[];
  shapes: { template: number; level: ShapeLevel }[];
  scorerVersion: string;
}

/** Chấm một chữ tiếng Nhật. Kana cần đúng đường cong, Kanji cần đúng cấu trúc nét. */
export function scoreJa(char: string, written: Stroke[], template: Stroke[], rivals: Rivals = {}, override?: Criteria): Result {
  const c = override ?? criteriaFor(char);
  const m = measure(written, template);
  const issues: Issue[] = [];
  if (m.missing.length) issues.push({ kind: "thieu-net", template: m.missing });
  if (m.extra.length) issues.push({ kind: "thua-net", written: m.extra });

  const wrongOrder = m.reorderGain > c.reorderGain;
  const shapes: Result["shapes"] = [];
  for (const s of m.strokes) {
    const pair = { written: s.written, template: s.template };
    if (wrongOrder && s.written !== s.template) issues.push({ kind: "sai-thu-tu", ...pair });
    if (s.reversedGain > c.reversedGain) issues.push({ kind: "sai-huong", ...pair });
    const level: ShapeLevel = s.shape <= c.shapeGood ? "tot" : s.shape <= c.shapeFair ? "kha" : "chua-giong";
    shapes.push({ template: s.template, level });
    const wrongLength = s.lengthRatio < c.minLength || s.lengthRatio > c.maxLength;
    if (level === "chua-giong" || wrongLength) issues.push({ kind: "chua-giong", ...pair });
    else if (s.offset > c.offset) issues.push({ kind: "lech-vi-tri", ...pair });
  }
  let closest = m.fit - c.rivalMargin;
  let lookalike: string | undefined;
  for (const [other, strokes] of Object.entries(rivals)) {
    const fit = measure(written, strokes).fit;
    if (fit < closest) { closest = fit; lookalike = other; }
  }
  if (lookalike) issues.push({ kind: "giong-chu-khac", char: lookalike });
  shapes.sort((a, b) => a.template - b.template);
  return { accepted: issues.every((i) => i.kind === "lech-vi-tri"), issues, shapes, scorerVersion: SCORER_VERSION };
}

export { traceJa, type Trace } from "./trace.ts";
