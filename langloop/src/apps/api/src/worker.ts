import { PgBoss } from "pg-boss";
import { loadConfig } from "./config.ts";

/** Worker: cùng mã với API, tiến trình riêng. Việc định kỳ và xử lý sự kiện sẽ đăng ký ở đây từ đợt M2. */
const boss = new PgBoss({ connectionString: loadConfig().databaseUrl });
boss.on("error", (e) => console.error("Hàng đợi lỗi:", e));
await boss.start();
console.log("Worker đã chạy");
for (const signal of ["SIGINT", "SIGTERM"] as const) process.once(signal, () => void boss.stop().then(() => process.exit(0)));
