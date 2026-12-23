import { readdir, readFile } from "node:fs/promises";
import { pathToFileURL } from "node:url";
import pg from "pg";
import { loadConfig } from "./config.ts";

const DIR = new URL("../migrations/", import.meta.url);

/** Chạy các tệp .sql chưa áp dụng, theo tên. Mỗi tệp một giao dịch, có khóa để hai bản phát hành không chạy chồng nhau. */
export async function migrate(databaseUrl: string): Promise<string[]> {
  const db = new pg.Client({ connectionString: databaseUrl });
  await db.connect();
  const applied: string[] = [];
  try {
    await db.query("select pg_advisory_lock(727001)");
    await db.query("create table if not exists public.schema_migration (name text primary key, applied_at timestamptz not null default now())");
    const done = new Set((await db.query<{ name: string }>("select name from public.schema_migration")).rows.map((r) => r.name));
    for (const name of (await readdir(DIR)).filter((f) => f.endsWith(".sql")).sort()) {
      if (done.has(name)) continue;
      const sql = await readFile(new URL(name, DIR), "utf8");
      await db.query("begin");
      try {
        await db.query(sql);
        await db.query("insert into public.schema_migration (name) values ($1)", [name]);
        await db.query("commit");
      } catch (e) { await db.query("rollback"); throw new Error(`Lỗi ở ${name}`, { cause: e }); }
      applied.push(name);
    }
  } finally { await db.end(); }
  return applied;
}

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) {
  const applied = await migrate(loadConfig().databaseUrl);
  console.log(applied.length ? `Đã áp dụng: ${applied.join(", ")}` : "Không có thay đổi mới");
}
