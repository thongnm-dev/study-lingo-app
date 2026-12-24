// Gói trang thử thành một tệp HTML duy nhất: node tools/stroke-lab/build.mjs
import { build } from "esbuild";
import { mkdirSync, readFileSync, writeFileSync } from "node:fs";
const dir = import.meta.dirname;
const { outputFiles } = await build({ entryPoints: [`${dir}/main.ts`], bundle: true, minify: true, charset: "utf8", target: "es2022", write: false, alias: { "@langloop/stroke-core": `${dir}/../../packages/stroke-core/src/index.ts` } });
const js = outputFiles[0].text.replaceAll("</script", "<\\/script");
mkdirSync(`${dir}/dist`, { recursive: true });
writeFileSync(`${dir}/dist/index.html`, readFileSync(`${dir}/index.html`, "utf8").replace("/*BUNDLE*/", () => js));
