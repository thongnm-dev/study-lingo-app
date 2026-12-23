// Chặn việc nhập sai chiều giữa các module. Quy tắc ở docs/06-architecture/system-architecture.md, mục 5 và 6.
import { readdirSync, readFileSync, statSync, existsSync } from "node:fs";
import { join, relative, resolve, dirname } from "node:path";

const root = resolve(import.meta.dirname, "..");
const LANGS = ["en", "ja", "zh"];
const API = {
  identity: [], content: [], learning: ["content", "identity"], exam: ["content", "identity"],
  gamification: [], notification: [],
  "lang-en": ["content", "learning", "identity"], "lang-ja": ["content", "learning", "identity"], "lang-zh": ["content", "learning", "identity"],
};
const walk = (d) => !existsSync(d) ? [] : readdirSync(d).flatMap((f) => {
  const p = join(d, f);
  if (["node_modules", "dist", ".next", ".expo"].includes(f)) return [];
  return statSync(p).isDirectory() ? walk(p) : /\.(ts|tsx|mts|js|mjs)$/.test(f) ? [p] : [];
});
const errors = [];
for (const file of [...walk(join(root, "apps")), ...walk(join(root, "packages"))]) {
  const rel = relative(root, file);
  const imports = [...readFileSync(file, "utf8").matchAll(/(?:from|import)\s*\(?\s*["']([^"']+)["']/g)].map((m) => m[1]);
  for (const spec of imports) {
    const target = spec.startsWith(".") ? relative(root, resolve(dirname(file), spec)) : spec;
    const fail = (why) => errors.push(`${rel}: nhập "${spec}". ${why}`);
    if (rel.startsWith("packages/stroke-core/") && /stroke-(ja|zh)/.test(target)) fail("stroke-core chỉ chứa hình học.");
    const own = LANGS.find((l) => new RegExp(`(stroke|lang)-${l}/|centers/${l}/`).test(rel));
    const other = LANGS.find((l) => l !== own && new RegExp(`(stroke|lang)-${l}(/|$)|centers/${l}(/|$)`).test(target));
    if (own && other) fail("Các ngôn ngữ không gọi lẫn nhau.");
    const from = rel.match(/^apps\/api\/src\/modules\/([^/]+)\//)?.[1], to = target.match(/^apps\/api\/src\/modules\/([^/]+)(\/.*)?$/);
    if (from && to && from !== to[1]) {
      if (!(from in API)) fail(`Module "${from}" chưa có trong bảng ranh giới.`);
      else if (!API[from].includes(to[1])) fail(`"${from}" không được gọi "${to[1]}".`);
      else if (!/^\/(index)(\.ts|\.js)?$/.test(to[2] ?? "/index")) fail("Chỉ được gọi qua cửa công khai index.ts.");
    }
  }
}
if (errors.length) { console.error(errors.join("\n")); process.exit(1); }
console.log("Ranh giới module: đạt");
