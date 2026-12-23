import { loadConfig } from "./config.ts";
import { createApp } from "./create-app.ts";

const config = loadConfig();
const app = await createApp(config);
await app.listen(config.port, "0.0.0.0");
