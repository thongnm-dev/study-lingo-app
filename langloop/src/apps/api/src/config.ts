export interface Config { env: "local" | "staging" | "production"; port: number; databaseUrl: string }

/** Đọc cấu hình từ biến môi trường. Thiếu thì dừng ngay lúc khởi động, không đợi tới khi có khách. */
export function loadConfig(env: NodeJS.ProcessEnv = process.env): Config {
  const name = env.APP_ENV ?? "local";
  if (name !== "local" && name !== "staging" && name !== "production") throw new Error(`APP_ENV không hợp lệ: ${name}`);
  const databaseUrl = env.DATABASE_URL ?? (name === "local" ? "postgres://langloop:langloop@localhost:5432/langloop" : undefined);
  if (!databaseUrl) throw new Error(`Thiếu DATABASE_URL cho môi trường ${name}`);
  const port = Number(env.PORT ?? 4000);
  if (!Number.isInteger(port) || port < 0 || port > 65535) throw new Error(`PORT không hợp lệ: ${env.PORT}`);
  return { env: name, port, databaseUrl };
}
