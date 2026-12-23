export interface Point { x: number; y: number; t?: number }
export type Stroke = Point[];

export const dist = (a: Point, b: Point) => Math.hypot(a.x - b.x, a.y - b.y);

export function length(s: Stroke): number {
  let sum = 0;
  for (let i = 1; i < s.length; i++) sum += dist(s[i - 1]!, s[i]!);
  return sum;
}

export function bounds(points: Point[]) {
  let x0 = Infinity, y0 = Infinity, x1 = -Infinity, y1 = -Infinity;
  for (const p of points) {
    x0 = Math.min(x0, p.x); y0 = Math.min(y0, p.y);
    x1 = Math.max(x1, p.x); y1 = Math.max(y1, p.y);
  }
  return { x0, y0, x1, y1, w: x1 - x0, h: y1 - y0, cx: (x0 + x1) / 2, cy: (y0 + y1) / 2 };
}

export function centroid(s: Stroke): Point {
  let x = 0, y = 0;
  for (const p of s) { x += p.x; y += p.y; }
  return { x: x / s.length, y: y / s.length };
}

/** Trung bình trượt 3 điểm, giữ nguyên hai đầu nét. */
export function smooth(s: Stroke): Stroke {
  if (s.length < 5) return s;
  return s.map((p, i) => {
    if (i === 0 || i === s.length - 1) return p;
    const a = s[i - 1]!, b = s[i + 1]!;
    return { x: (a.x + 2 * p.x + b.x) / 4, y: (a.y + 2 * p.y + b.y) / 4 };
  });
}

/** Lấy lại n điểm cách đều nhau theo chiều dài nét. */
export function resample(s: Stroke, n: number): Stroke {
  if (s.length === 0) return [];
  const total = length(s);
  if (total === 0) return Array.from({ length: n }, () => ({ x: s[0]!.x, y: s[0]!.y }));
  const step = total / (n - 1);
  const out: Stroke = [{ x: s[0]!.x, y: s[0]!.y }];
  let walked = 0, i = 1;
  while (out.length < n - 1) {
    const target = out.length * step;
    while (i < s.length - 1 && walked + dist(s[i - 1]!, s[i]!) < target) {
      walked += dist(s[i - 1]!, s[i]!);
      i++;
    }
    const a = s[i - 1]!, b = s[i]!, d = dist(a, b);
    const f = d === 0 ? 0 : Math.min(1, (target - walked) / d);
    out.push({ x: a.x + (b.x - a.x) * f, y: a.y + (b.y - a.y) * f });
  }
  const last = s[s.length - 1]!;
  out.push({ x: last.x, y: last.y });
  return out;
}

export function meanDistance(a: Stroke, b: Stroke): number {
  let sum = 0;
  for (let i = 0; i < a.length; i++) sum += dist(a[i]!, b[i]!);
  return sum / a.length;
}
