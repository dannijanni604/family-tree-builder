import { createApp } from "./app";

// Load .env if present (Node >= 20.12), without an extra dependency.
try { (process as any).loadEnvFile?.(); } catch { /* no .env file */ }

const port = Number(process.env.PORT ?? 3000);
const app = createApp();
app.listen(port, () => {
  console.log(`Family Tree Builder backend listening on http://localhost:${port}`);
  console.log(`Health: http://localhost:${port}/health`);
});
