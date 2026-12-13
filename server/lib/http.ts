import { MongoError, MongoServerError } from "mongodb";
import { connection, type NextRequest } from "next/server";
import { ZodError } from "zod";
import { objectId } from "./validation";

export class ApiError extends Error {
  constructor(public status: number, public code: string, message: string) {
    super(message);
  }
}

export function found<T>(data: T | null): T {
  if (data === null) throw new ApiError(404, "NOT_FOUND", "Resource not found");
  return data;
}

export function ok(data: unknown, status = 200, meta?: object) {
  return Response.json({ data, meta }, { status });
}

// Giới hạn cả nội dung thực nhận khi request không có Content-Length.
export async function body(request: Request): Promise<unknown> {
  if (request.headers.get("content-type")?.split(";")[0].trim() !== "application/json") {
    throw new ApiError(415, "CONTENT_TYPE", "Expected application/json");
  }
  const reader = request.body?.getReader();
  const chunks: Uint8Array[] = [];
  let size = 0;
  while (reader) {
    const { done, value } = await reader.read();
    if (done) break;
    size += value.length;
    if (size > 32768) {
      await reader.cancel();
      throw new ApiError(413, "BODY_TOO_LARGE", "Maximum body size is 32 KiB");
    }
    chunks.push(value);
  }
  try {
    return JSON.parse(Buffer.concat(chunks).toString("utf8"));
  } catch {
    throw new ApiError(400, "INVALID_JSON", "Invalid JSON body");
  }
}

// Chỉ log mã chẩn đoán. Thông báo gốc của driver có thể chứa thông tin kết nối.
export function databaseFailure(error: unknown) {
  if (!(error instanceof MongoError)) return;
  if (error instanceof MongoServerError && error.code === 11000) {
    return new ApiError(409, "CONFLICT", "Email or category name already in use");
  }
  const code = error.code === 18 || /bad auth|authentication failed/i.test(error.message)
    ? "DB_AUTH"
    : error.code === 13 || /not authorized|unauthorized/i.test(error.message)
      ? "DB_ACCESS" : "DB_UNAVAILABLE";
  console.error("Todart API:", code, error.name, error.code);
  return new ApiError(503, code, "Database unavailable");
}

function failure(error: unknown) {
  function fail(status: number, code: string, message: string, fields?: string[]) {
    return Response.json({ error: { code, message, fields } }, { status });
  }
  if (error instanceof ApiError) return fail(error.status, error.code, error.message);
  if (error instanceof ZodError) {
    return fail(400, "INVALID_INPUT", "Check request fields",
      error.issues.map((issue) => issue.path.join(".") || "request"));
  }
  const dbError = databaseFailure(error);
  if (dbError) return fail(dbError.status, dbError.code, dbError.message);
  // Không đưa URL Atlas, token, mật khẩu hay stack trace vào response hoặc log.
  console.error("Todart API:", error instanceof Error ? error.name : "Unexpected error");
  return fail(500, "INTERNAL_ERROR", "Server error");
}

type Context = { params: Promise<{ id?: string }> };

// Next.js trả params qua Promise. Chuẩn hoá ID, lỗi và cache header ở một chỗ cho mọi route.
export function endpoint(handler: (request: NextRequest, id: string) => Promise<Response>) {
  return async (request: NextRequest, context: Context) => {
    // Đợi HTTP request thật trước khi đọc session, cấu hình OAuth hoặc truy vấn Mongo.
    await connection();
    let response: Response;
    try {
      const id = (await context.params)?.id;
      response = await handler(request, id === undefined ? "" : objectId.parse(id));
    } catch (error) {
      response = failure(error);
    }
    response.headers.set("Cache-Control", "private, no-store");
    return response;
  };
}
