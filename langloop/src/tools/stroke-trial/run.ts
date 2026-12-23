/** Thử bộ chấm với người viết giả lập. Không thay cho việc thử với người thật. */
import { readFileSync, writeFileSync } from "node:fs";
import { scoreJa, type Result } from "../../packages/stroke-ja/src/index.ts";
import { scoreZh } from "../../packages/stroke-zh/src/index.ts";
import type { Stroke } from "../../packages/stroke-core/src/index.ts";
import { rng, write, writer } from "./simulate.ts";

const load = (l: string): Record<string, Stroke[]> => {
  const raw = JSON.parse(readFileSync(new URL(`../../packages/stroke-${l}/data/trial.json`, import.meta.url), "utf8")).chars;
  return Object.fromEntries(Object.entries(raw as Record<string, number[][][]>).map(([c, ss]) => [c, ss.map((s) => s.map(([x, y]) => ({ x: x!, y: y! })))]));
};
const ja = load("ja"), zh = load("zh");
export const templates = { ja, zh };
const TRIAL = { ja: [..."あきさぬねわれはほるシツソナネ日本人山学"], zh: [..."你好我是叫名字学习人"] };
export const LOOKALIKE: [string, string][] = [..."シツ,ツシ,ソン,ンソ,ねわ,ねれ,れわ,われ,ぬめ,めぬ,さち,ちさ,本未,未末,末未".split(",")].map((p) => [p[0]!, p[1]!]);
export const LOOKZH: [string, string][] = [..."人入,入人,人八,天夫,夫天".split(",")].map((p) => [p[0]!, p[1]!]);
export type Lang = "ja" | "zh";
export const score = (l: Lang, c: string, w: Stroke[], t: Stroke[]): Result => {
  const data = l === "ja" ? ja : zh;
  const rivals = Object.fromEntries((l === "ja" ? LOOKALIKE : LOOKZH).filter(([a]) => a === c).map(([, b]) => [b, data[b]!]));
  return l === "ja" ? scoreJa(c, w, t, rivals) : scoreZh(w, t, rivals);
};

export function trial(seed: number, writers: number, repeats: number, stress = 1) {
  const tally: Record<string, { ok: number; n: number; bad: Record<string, number> }> = {};
  const add = (key: string, ok: boolean, label: string) => {
    const t = (tally[key] ??= { ok: 0, n: 0, bad: {} });
    t.n++; if (ok) t.ok++; else t.bad[label] = (t.bad[label] ?? 0) + 1;
  };
  const r = rng(seed);
  for (let w = 0; w < writers; w++) {
    const level = w / (writers - 1), hand = writer(r, level * stress);
    const band = level < 0.34 ? "nắn nót" : level < 0.67 ? "bình thường" : "vội";
    for (let k = 0; k < repeats; k++) for (const l of ["ja", "zh"] as Lang[]) {
      const data = l === "ja" ? ja : zh;
      for (const c of TRIAL[l]) {
        const t = data[c]!, draw = () => write(t, hand, r);
        const good = score(l, c, draw(), t);
        const why = `${c}:${[...new Set(good.issues.filter((i) => i.kind !== "lech-vi-tri").map((i) => i.kind))].join("+")}`;
        add(`${l} viết đúng`, good.accepted, why); add(`viết đúng, ${band}`, good.accepted, why);
        const has = (x: Result, kind: string) => x.issues.some((i) => i.kind === kind);
        if (t.length > 1) {
          const i = Math.floor(r.next() * (t.length - 1)), s = draw(); [s[i], s[i + 1]] = [s[i + 1]!, s[i]!];
          add(`${l} sai thứ tự`, has(score(l, c, s, t), "sai-thu-tu"), `${c}${i + 1}-${i + 2}`);
          const d = draw(); d.splice(Math.floor(r.next() * d.length), 1);
          add(`${l} thiếu nét`, has(score(l, c, d, t), "thieu-net"), c);
          const j = draw(); j.splice(i, 2, [...j[i]!, ...j[i + 1]!]);
          add(`${l} viết liền hai nét`, !score(l, c, j, t).accepted, c);
        }
        const v = draw(), q = Math.floor(r.next() * v.length); v[q] = [...v[q]!].reverse();
        add(`${l} ngược hướng`, has(score(l, c, v, t), "sai-huong"), `${c}${q + 1}`);
      }
      for (const [target, other] of l === "ja" ? LOOKALIKE : LOOKZH) {
        const x = score(l, target, write(data[other]!, hand, r), data[target]!);
        add(`${l} viết nhầm chữ giống`, !x.accepted, `${other} thay ${target}`);
      }
    }
  }
  return tally;
}

/** Cùng một chữ từ hai nguồn vẽ độc lập: mẫu Trung viết theo chuẩn Trung, chấm bằng mẫu Nhật và ngược lại. */
export function crossSource() {
  return [..."日本人山学"].map((c) => ({ c, ja: scoreJa(c, zh[c]!, ja[c]!), zh: scoreZh(ja[c]!, zh[c]!) }));
}

if (process.argv[1]?.endsWith("run.ts")) {
  const seed = Number(process.argv[2] ?? 2);
  const stress = Number(process.argv[3] ?? 1);
  const t0 = performance.now(), res = trial(seed, 30, 6, stress), ms = performance.now() - t0;
  let n = 0;
  for (const [k, v] of Object.entries(res).sort()) {
    if (!k.startsWith("viết đúng")) n += v.n;
    const top = Object.entries(v.bad).sort((a, b) => b[1] - a[1]).slice(0, 7).map(([a, b]) => `${a} ${b}`).join(", ");
    console.log(`${k.padEnd(28)} ${((100 * v.ok) / v.n).toFixed(1).padStart(5)}%  n=${v.n}  hỏng: ${top}`);
  }
  console.log(`thời gian mỗi chữ: ${(ms / n).toFixed(3)}ms`);
  for (const x of crossSource()) console.log(x.c, "mẫu Nhật:", x.ja.accepted, x.ja.issues.map((i) => i.kind).join(","), "| mẫu Trung:", x.zh.accepted, x.zh.issues.map((i) => i.kind).join(","));
  if (process.argv[4]) writeFileSync(process.argv[4], JSON.stringify(res, null, 1));
}
