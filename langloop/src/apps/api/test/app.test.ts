import { afterAll, beforeAll, describe, expect, it } from "vitest";
import pg from "pg";
import type { NestFastifyApplication } from "@nestjs/platform-fastify";
import { loadConfig } from "../src/config.ts";
import { createApp } from "../src/create-app.ts";
import { migrate } from "../src/migrate.ts";

describe("cấu hình", () => {
  it("bắt buộc DATABASE_URL khi không chạy ở máy cá nhân", () => {
    expect(() => loadConfig({ APP_ENV: "production" })).toThrow("DATABASE_URL");
    expect(() => loadConfig({ APP_ENV: "khac" })).toThrow("APP_ENV");
    expect(loadConfig({}).env).toBe("local");
  });
});

describe("API khi mất cơ sở dữ liệu", () => {
  it("vẫn báo sống nhưng chưa sẵn sàng", async () => {
    const app = await createApp({ env: "local", port: 0, databaseUrl: "postgres://x:x@127.0.0.1:1/x" }, false);
    await app.init();
    expect((await app.inject("/health/live")).statusCode).toBe(200);
    expect((await app.inject("/health/ready")).statusCode).toBe(503);
    await app.close();
  });
});

const url = process.env.TEST_DATABASE_URL;
describe.skipIf(!url)("API với PostgreSQL thật", () => {
  let app: NestFastifyApplication;
  beforeAll(async () => { app = await createApp({ env: "local", port: 0, databaseUrl: url! }, false); await app.init(); });
  afterAll(() => app.close());
  it("sẵn sàng nhận khách", async () => expect((await app.inject("/health/ready")).json()).toEqual({ status: "ok" }));
  it("chạy di chuyển hai lần cùng lúc vẫn chỉ áp dụng một lần", async () => {
    const runs = await Promise.all([migrate(url!), migrate(url!)]);
    expect(runs.flat().length).toBeLessThanOrEqual(1);
    const db = new pg.Client({ connectionString: url! });
    await db.connect();
    const { rows } = await db.query("select count(*)::int n from information_schema.schemata where schema_name in ('identity','content','learning','gamification','exam','notification','lang_en','lang_ja','lang_zh')");
    await db.end();
    expect(rows[0].n).toBe(9);
  });
});
