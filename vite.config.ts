import { defineConfig } from "vite";
import { cloudflare } from "@hono/vite-build/cloudflare";
export default defineConfig({ plugins: [cloudflare({ entry: "src/worker.ts" })], build: { sourcemap: true } });
