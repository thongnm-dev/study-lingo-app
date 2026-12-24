import type { Stroke } from "../../packages/stroke-core/src/index.ts";

/** Bộ sinh số ngẫu nhiên có hạt giống, để mỗi lần chạy cho cùng kết quả. */
export function rng(seed: number) {
  let a = seed >>> 0;
  const next = () => {
    a = (a + 0x6d2b79f5) >>> 0;
    let t = Math.imul(a ^ (a >>> 15), 1 | a);
    t = (t + Math.imul(t ^ (t >>> 7), 61 | t)) ^ t;
    return ((t ^ (t >>> 14)) >>> 0) / 4294967296;
  };
  const normal = () => Math.sqrt(-2 * Math.log(1 - next())) * Math.cos(2 * Math.PI * next());
  return { next, normal };
}
type Rng = ReturnType<typeof rng>;

/** Thói quen của một người viết giả lập. level 0 là viết nắn nót, 1 là viết vội. */
export function writer(r: Rng, level: number) {
  return {
    level, slant: r.normal() * 0.08 * (0.5 + level), aspect: 1 + r.normal() * 0.08,
    size: 0.65 + r.next() * 0.35, dx: r.normal() * 0.05, dy: r.normal() * 0.05,
    place: 0.012 + 0.022 * level, bend: 0.008 + 0.022 * level, scale: 0.06 + 0.1 * level,
    turn: 0.03 + 0.07 * level, tremor: 0.002 + 0.004 * level,
  };
}

export function write(template: Stroke[], w: ReturnType<typeof writer>, r: Rng): Stroke[] {
  return template.map((s) => {
    const cx = s.reduce((a, p) => a + p.x, 0) / s.length, cy = s.reduce((a, p) => a + p.y, 0) / s.length;
    const px = r.normal() * w.place, py = r.normal() * w.place, k = 1 + r.normal() * w.scale, th = r.normal() * w.turn;
    const bx = r.normal() * w.bend, by = r.normal() * w.bend, phase = r.next() * Math.PI;
    return s.map((p, i) => {
      const u = i / Math.max(1, s.length - 1), wave = Math.sin(Math.PI * u * 1.5 + phase);
      const x0 = (p.x - cx) * k, y0 = (p.y - cy) * k;
      const x = cx + x0 * Math.cos(th) - y0 * Math.sin(th) + px + bx * wave + r.normal() * w.tremor;
      const y = cy + x0 * Math.sin(th) + y0 * Math.cos(th) + py + by * wave + r.normal() * w.tremor;
      return { x: 0.5 + ((x - 0.5) * w.aspect - (y - 0.5) * w.slant) * w.size + w.dx, y: 0.5 + (y - 0.5) * w.size + w.dy };
    });
  });
}
