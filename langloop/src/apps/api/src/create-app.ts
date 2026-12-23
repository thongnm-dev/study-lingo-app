import "reflect-metadata";
import { NestFactory } from "@nestjs/core";
import { FastifyAdapter, type NestFastifyApplication } from "@nestjs/platform-fastify";
import { AppModule } from "./app.module.ts";
import type { Config } from "./config.ts";

export async function createApp(config: Config, logger: false | undefined = undefined) {
  const options = logger === false ? { logger: false as const } : {};
  const app = await NestFactory.create<NestFastifyApplication>(AppModule.register(config), new FastifyAdapter(), options);
  app.setGlobalPrefix("v1", { exclude: ["health/live", "health/ready"] });
  app.enableShutdownHooks();
  return app;
}
