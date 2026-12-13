import { readFile } from "node:fs/promises";
import { join } from "node:path";

export async function GET() {
  const css = await readFile(join(process.cwd(), "node_modules/swagger-ui-dist/swagger-ui.css"));
  return new Response(css, { headers: { "Content-Type": "text/css; charset=utf-8" } });
}
