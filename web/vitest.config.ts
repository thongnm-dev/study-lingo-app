import { defineConfig } from "vitest/config";
export default defineConfig({ test: { include: ["packages/**/*.test.ts", "site/src/**/*.test.ts", "tools/**/*.test.ts"] } });
