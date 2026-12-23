import { Controller, Get, Inject, ServiceUnavailableException } from "@nestjs/common";
import type { Pool } from "pg";
import { POOL } from "./tokens.ts";

@Controller("health")
export class HealthController {
  constructor(@Inject(POOL) private readonly pool: Pool) {}

  /** Tiến trình còn sống. */
  @Get("live")
  live() { return { status: "ok" }; }

  /** Sẵn sàng nhận khách: kết nối được cơ sở dữ liệu. */
  @Get("ready")
  async ready() {
    try { await this.pool.query("select 1"); } catch { throw new ServiceUnavailableException({ status: "database_unavailable" }); }
    return { status: "ok" };
  }
}
