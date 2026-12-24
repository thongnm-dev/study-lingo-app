import { meanDistance, resample, type Stroke } from "@langloop/stroke-core";

/** Nét vừa tô có đúng là nét đang cần tô không. template là nét người học đã tô nhầm. */
export type Trace = { kind: "dung" } | { kind: "sai-thu-tu"; template: number } | { kind: "sai-huong" } | { kind: "chua-sat" };

const points = 24, margin = 0.03, far = 0.16;

/** So một nét tô với nét mờ ngay bên dưới. Khác với scoreJa, vị trí được so trực tiếp vì người học viết đè lên mẫu. */
export function traceJa(written: Stroke, template: Stroke[], index: number): Trace {
  const w = resample(written, points);
  const forward = template.map((t) => meanDistance(w, resample(t, points)));
  const backward = template.map((t) => meanDistance(w, resample([...t].reverse(), points)));
  const near = template.map((_, i) => Math.min(forward[i]!, backward[i]!));
  const closest = near.indexOf(Math.min(...near));
  if (near[closest]! + margin < near[index]!) return { kind: "sai-thu-tu", template: closest };
  if (backward[index]! + margin < forward[index]!) return { kind: "sai-huong" };
  return forward[index]! > far ? { kind: "chua-sat" } : { kind: "dung" };
}
