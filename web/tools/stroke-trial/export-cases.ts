/** Xuất ca kiểm thử chung: chữ viết giả lập và kết quả của bản TypeScript. Bản Dart trong app phải cho cùng kết quả. */
import { writeFileSync } from "node:fs";
import type { Stroke } from "../../packages/stroke-core/src/index.ts";
import { LOOKALIKE, LOOKZH, score, templates, type Lang } from "./run.ts";
import { rng, write, writer } from "./simulate.ts";

const r = rng(7);
const round = (s: Stroke[]) => s.map((k) => k.map((p) => [+p.x.toFixed(4), +p.y.toFixed(4)] as const));
const cases: object[] = [];
for (const lang of ["ja", "zh"] as Lang[]) {
  const data = templates[lang];
  const add = (char: string, drawn: Stroke[]) => {
    const written = round(drawn);
    const result = score(lang, char, written.map((k) => k.map(([x, y]) => ({ x, y }))), data[char]!);
    cases.push({ lang, char, written, accepted: result.accepted, issues: result.issues });
  };
  Object.keys(data).forEach((char, n) => {
    const t = data[char]!, hand = writer(r, (n % 4) / 2), draw = () => write(t, hand, r);
    add(char, draw());
    const back = draw(), q = Math.floor(r.next() * back.length);
    back[q] = [...back[q]!].reverse();
    add(char, back);
    if (t.length > 1) {
      add(char, draw().slice(1));
      const swapped = draw();
      [swapped[0], swapped[1]] = [swapped[1]!, swapped[0]!];
      add(char, swapped);
    }
    add(char, [...draw(), [{ x: 0.1, y: 0.9 }, { x: 0.3, y: 0.95 }]]);
  });
  for (const [target, other] of lang === "ja" ? LOOKALIKE : LOOKZH) add(target, write(data[other]!, writer(r, 0.5), r));
}
writeFileSync(process.argv[2]!, JSON.stringify(cases));
console.log(`${cases.length} ca`);
