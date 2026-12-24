import { assign } from "./assign.ts";
import { bounds, centroid, length, meanDistance, resample, smooth, type Point, type Stroke } from "./geometry.ts";

/**
 * Đo sự khác nhau giữa chữ viết và chữ mẫu. Chỉ có hình học, không có luật đạt hay chưa đạt:
 * mỗi ngôn ngữ tự quyết ở stroke-ja và stroke-zh.
 * Mọi tọa độ nằm trong khung 0 đến 1, trục y hướng xuống.
 */
export interface StrokeMeasure {
  /** Vị trí của nét trong chữ người học viết, từ 0. */
  written: number;
  /** Nét mẫu khớp nhất, từ 0. */
  template: number;
  /** Độ lệch hình dạng sau khi bỏ qua vị trí. 0 là trùng khít. */
  shape: number;
  /** Độ lệch tâm nét trong chữ. */
  offset: number;
  /** Chiều dài so với nét mẫu. */
  lengthRatio: number;
  /** Lợi ích khi đảo chiều nét. Dương nghĩa là viết ngược khớp hơn. */
  reversedGain: number;
}

export interface Measurement {
  writtenCount: number;
  templateCount: number;
  strokes: StrokeMeasure[];
  /** Nét mẫu không có nét viết nào khớp. */
  missing: number[];
  /** Nét viết thừa. */
  extra: number[];
  /** Mức khớp tăng thêm khi đổi thứ tự nét so với thứ tự mẫu, tính trung bình trên các nét bị đổi. */
  reorderGain: number;
  /** Độ lệch trung bình của cả chữ, tính cả vị trí nét. Dùng để so với chữ dễ nhầm. Infinity nếu khác số nét. */
  fit: number;
}

const SAMPLES = 24;
/** Chạm nhầm: quá ngắn để là một nét, kể cả nét chấm. */
const MIN_STROKE = 0.015;

export function clean(strokes: Stroke[]): Stroke[] {
  return strokes.filter((s) => s.length > 1 && length(s) >= MIN_STROKE).map(smooth);
}

/** Đưa chữ viết về cùng tâm và cỡ với chữ mẫu, cho phép lệch tỷ lệ ngang dọc tối đa 25%. */
function align(written: Stroke[], template: Stroke[]): Stroke[] {
  const a = bounds(written.flat()), b = bounds(template.flat());
  const uniform = Math.max(b.w, b.h) / Math.max(a.w, a.h, 1e-6);
  const axis = (from: number, to: number) => {
    if (to < 0.2 || from < 1e-6) return uniform;
    return Math.min(uniform * 1.25, Math.max(uniform / 1.25, to / from));
  };
  const sx = axis(a.w, b.w), sy = axis(a.h, b.h);
  return written.map((s) => s.map((p): Point => ({ x: (p.x - a.cx) * sx + b.cx, y: (p.y - a.cy) * sy + b.cy })));
}

export function measure(rawWritten: Stroke[], template: Stroke[]): Measurement {
  const cleaned = clean(rawWritten);
  const base = { writtenCount: cleaned.length, templateCount: template.length };
  if (cleaned.length === 0) {
    return { ...base, strokes: [], missing: template.map((_, i) => i), extra: [], reorderGain: 0, fit: Infinity };
  }
  const written = align(cleaned, template).map((s) => resample(s, SAMPLES));
  const model = template.map((s) => resample(s, SAMPLES));
  const forward = written.map((w) => model.map((m) => meanDistance(w, m)));
  const backward = written.map((w) => { const r = [...w].reverse(); return model.map((m) => meanDistance(r, m)); });
  const cost = forward.map((row, i) => row.map((f, j) => Math.min(f, backward[i]![j]!)));

  const wide = written.length <= model.length;
  const matched = wide ? assign(cost) : assign(model.map((_, j) => cost.map((row) => row[j]!)));
  const pairs: [number, number][] = matched.map((j, i) => (wide ? [i, j] : [j, i]));
  pairs.sort((a, b) => a[0] - b[0]);

  let reorderGain = 0;
  if (written.length === model.length) {
    const moved = pairs.filter(([i, j]) => i !== j);
    if (moved.length) reorderGain = moved.reduce((sum, [i, j]) => sum + cost[i]![i]! - cost[i]![j]!, 0) / moved.length;
  }

  const strokes = pairs.map(([i, j]): StrokeMeasure => {
    const w = written[i]!, m = model[j]!;
    const cw = centroid(w), cm = centroid(m);
    const centred = (s: Stroke) => s.map((p) => ({ x: p.x - cw.x + cm.x, y: p.y - cw.y + cm.y }));
    const f = meanDistance(centred(w), m), b = meanDistance(centred([...w].reverse()), m);
    return {
      written: i, template: j, shape: Math.min(f, b),
      offset: Math.hypot(cw.x - cm.x, cw.y - cm.y),
      lengthRatio: length(w) / Math.max(length(m), 1e-6),
      reversedGain: f - b,
    };
  });
  const usedW = new Set(pairs.map((p) => p[0])), usedM = new Set(pairs.map((p) => p[1]));
  const fit = written.length === model.length ? forward.reduce((sum, row, i) => sum + row[i]!, 0) / model.length : Infinity;
  return {
    ...base, strokes, reorderGain, fit,
    missing: model.map((_, j) => j).filter((j) => !usedM.has(j)),
    extra: written.map((_, i) => i).filter((i) => !usedW.has(i)),
  };
}
