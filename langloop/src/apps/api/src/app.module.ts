import { Module, type DynamicModule, type OnApplicationShutdown, Inject } from "@nestjs/common";
import pg from "pg";
import type { Config } from "./config.ts";
import { HealthController } from "./health.controller.ts";
import { POOL } from "./tokens.ts";

@Module({})
export class AppModule implements OnApplicationShutdown {
  constructor(@Inject(POOL) private readonly pool: pg.Pool) {}

  static register(config: Config): DynamicModule {
    const useFactory = () => {
      const pool = new pg.Pool({ connectionString: config.databaseUrl, connectionTimeoutMillis: 3000 });
      pool.on("error", (e) => console.error("Mất kết nối cơ sở dữ liệu:", e.message));
      return pool;
    };
    return { module: AppModule, controllers: [HealthController], providers: [{ provide: POOL, useFactory }] };
  }

  async onApplicationShutdown() { await this.pool.end(); }
}
