import { readFile } from "node:fs/promises";
import { join } from "node:path";

// Dùng bundle từ dependency đã khóa phiên bản, không cần tải JavaScript từ CDN.
export async function GET() {
  const js = await readFile(join(process.cwd(), "node_modules/swagger-ui-dist/swagger-ui-bundle.js"));
  return new Response(js, { headers: { "Content-Type": "text/javascript; charset=utf-8" } });
}
