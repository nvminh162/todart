import { z } from "zod";
import {
  credentials, registration, googleLogin, createCategory, editCategory, createTask,
  editTask, editStatus, editProfile, objectId, taskQuery,
} from "@/lib/validation";

// Dùng đầu vào của Zod vì client gửi chuỗi ISO, còn backend chuyển thành Date sau khi parse.
function input(schema: z.ZodType) {
  const result = z.toJSONSchema(schema, { io: "input" });
  delete result.$schema;
  return result;
}

const ref = (name: string) => ({ $ref: "#/components/schemas/" + name });
const array = (items: object) => ({ type: "array", items });
const object = (properties: Record<string, unknown>) => ({
  type: "object", properties, required: Object.keys(properties),
});
const date = { type: "string", format: "date-time" };
const id = input(objectId);
const text = { type: "string" };
const count = { type: "integer", minimum: 0 };
const record = { id, createdAt: date, updatedAt: date };
const user = ref("User");
const task = ref("Task");
const category = ref("Category");
const session = { user, expiresAt: date };
const credentialsExample = { email: "minh@example.com", password: "" };
const taskExample = {
  title: "Thử Swagger UI", description: "Kiểm tra API Todart", priority: "high",
  status: "todo", starred: true, categoryId: null, dueDate: null,
  steps: [{ title: "Tạo công việc", done: true }, { title: "Xem danh sách", done: false }],
};

const schemas = {
  User: object({ ...record, email: { type: "string", format: "email" }, name: text, bio: { type: ["string", "null"] } }),
  Session: object({ ...session, accessToken: text }),
  Category: object({ ...record, userId: id, ...input(createCategory).properties }),
  Task: object({ ...record, userId: id, ...input(createTask).properties,
    completedAt: { anyOf: [date, { type: "null" }] } }),
  Pagination: object({ page: count, limit: count, total: count, totalPages: count }),
  Error: object({ error: {
    type: "object", required: ["code", "message"], properties: { code: text, message: text, fields: array(text) },
  } }),
};

const json = (schema: object, example?: object) => ({ "application/json": { schema, example } });
const request = (schema: z.ZodType, example: object, patch = false) => ({
  required: true,
  content: json({ ...input(schema), ...(patch && { minProperties: 1 }) }, example),
});
const byId = [{ name: "id", in: "path", required: true, schema: id, description: "Sao chép id từ kết quả GET hoặc POST." }];
const sessionMode = [{
  name: "session", in: "query", schema: { type: "string", enum: ["bearer", "cookie"], default: "bearer" },
  description: "bearer trả accessToken. cookie đặt phiên web HttpOnly trên trình duyệt.",
}];

// Dạng enum phẳng giúp Swagger UI hiển thị menu chọn trạng thái, kể cả bộ lọc open.
const filters = Object.entries(input(taskQuery).properties ?? {}).map(([name, schema]) => ({
  name, in: "query",
  schema: name === "status" ? { type: "string", enum: [...editStatus.shape.status.options, "open"] }
    : name === "categoryId" ? text : schema,
  description: ({
    search: "Tìm trong tiêu đề, mô tả và checklist.",
    categoryId: "ID danh mục hoặc none để tìm việc chưa phân loại.",
    dueFrom: "Hạn từ thời điểm này, ví dụ 2026-01-01T00:00:00Z.",
    dueTo: "Hạn đến thời điểm này, gồm cả mốc kết thúc.",
    status: "open gồm cả todo và in_progress.",
  } as Record<string, string>)[name],
}));

type Options = {
  public?: boolean;
  parameters?: object[];
  body?: object;
  created?: boolean;
  paginated?: boolean;
  errors?: number[];
  description?: string;
};
const errors: Record<number, string> = {
  400: "Dữ liệu không hợp lệ", 401: "Sai thông tin đăng nhập hoặc phiên không hợp lệ",
  403: "Origin không hợp lệ", 404: "Không tìm thấy trong tài khoản hiện tại",
  409: "Email hoặc tên danh mục đã tồn tại", 413: "Nội dung vượt 32 KiB",
  415: "Cần gửi application/json", 429: "Quá nhiều lần thử", 503: "Dịch vụ chưa sẵn sàng",
};

// Mỗi phản hồi thành công bọc trong data. Meta chỉ xuất hiện ở danh sách phân trang.
function operation(tag: string, summary: string, data: object, options: Options = {}) {
  const codes = new Set([503, ...(!options.public ? [401] : []),
    ...(options.body ? [400, 413, 415] : []), ...(options.errors ?? [])]);
  const envelope = object({ data, ...(options.paginated && { meta: ref("Pagination") }) });
  return {
    tags: [tag], summary, description: options.description, parameters: options.parameters,
    security: options.public ? [] : undefined,
    requestBody: options.body,
    responses: {
      [options.created ? 201 : 200]: { description: "Thành công", content: json(envelope) },
      ...Object.fromEntries([...codes].map((code) => [
        code, { description: errors[code], content: json(ref("Error")) },
      ])),
      default: { description: "Lỗi máy chủ", content: json(ref("Error")) },
    },
  };
}

const login = { oneOf: [ref("Session"), { ...object(session), additionalProperties: false }] };
const auth = { public: true, parameters: sessionMode };
const detail = { parameters: byId, errors: [400, 404] };
const update = { ...detail, errors: [403, 404] };

export function GET() {
  return Response.json({
    openapi: "3.1.0",
    info: {
      title: "Todart API", version: "1.0.0",
      description: "Đăng nhập ở [Todart](/) để dùng cookie, hoặc gọi POST /auth/login để dùng Bearer. " +
        "Swagger tự nhận token trong tab này. Thao tác ghi và xóa sẽ thay đổi dữ liệu thật của tài khoản.",
    },
    servers: [{ url: "/api/v1" }],
    components: { schemas, securitySchemes: {
      bearerAuth: { type: "http", scheme: "bearer", bearerFormat: "JWT", description: "Chỉ dán accessToken, bỏ tiền tố Bearer." },
      webSession: { type: "apiKey", in: "cookie", name: "todart_session", description: "Cookie HttpOnly được trình duyệt gửi tự động sau khi đăng nhập Todart." },
    } },
    security: [{ bearerAuth: [] }, { webSession: [] }],
    tags: ["Hệ thống", "Đăng nhập", "Hồ sơ", "Công việc", "Danh mục", "Thống kê"].map((name) => ({ name })),
    paths: {
      "/health": { get: operation("Hệ thống", "Kiểm tra kết nối MongoDB", object({ status: { const: "ok" } }), { public: true }) },
      "/auth/register": { post: operation("Đăng nhập", "Tạo tài khoản", login, {
        ...auth, body: request(registration, { name: "Minh", ...credentialsExample }), errors: [403, 409, 429],
        description: "Nhập email của bạn và mật khẩu từ 8 đến 128 ký tự trước khi tạo tài khoản.",
      }) },
      "/auth/login": { post: operation("Đăng nhập", "Đăng nhập bằng email", login, {
        ...auth, body: request(credentials, credentialsExample), errors: [401, 403, 429],
      }) },
      "/auth/google": { post: operation("Đăng nhập", "Đổi Google ID token của Flutter", ref("Session"), {
        public: true, body: request(googleLogin, { idToken: "Google ID token" }), errors: [401, 409],
        description: "Trên web, [đăng nhập Google](/api/auth/signin/google) rồi trở lại /swagger. Google tự xử lý callback.",
      }) },
      "/auth/logout": { post: operation("Đăng nhập", "Hủy phiên hiện tại", object({ loggedOut: { type: "boolean" } }), { errors: [403] }) },
      "/users/me": {
        get: operation("Hồ sơ", "Xem tài khoản hiện tại", user, { errors: [404] }),
        patch: operation("Hồ sơ", "Cập nhật hồ sơ", user, {
          body: request(editProfile, { name: "Minh", bio: "Flutter Developer" }, true), errors: [403, 404],
        }),
      },
      "/tasks": {
        get: operation("Công việc", "Tìm kiếm, lọc và phân trang", array(task), { parameters: filters, paginated: true, errors: [400] }),
        post: operation("Công việc", "Tạo công việc", task, {
          body: request(createTask, taskExample), created: true, errors: [403, 404],
        }),
      },
      "/tasks/{id}": {
        get: operation("Công việc", "Xem chi tiết", task, detail),
        patch: operation("Công việc", "Chỉnh sửa công việc", task, {
          ...update, body: request(editTask, { priority: "high", starred: true }, true),
          description: "Chỉ gửi trường cần sửa. Gửi null để bỏ hạn, mô tả hoặc danh mục. steps thay toàn bộ checklist.",
        }),
        delete: operation("Công việc", "Xóa vĩnh viễn công việc", object({ id }), { ...detail, errors: [400, 403, 404] }),
      },
      "/tasks/{id}/status": { patch: operation("Công việc", "Đổi trạng thái", task, {
        ...update, body: request(editStatus, { status: "done" }),
      }) },
      "/categories": {
        get: operation("Danh mục", "Liệt kê danh mục", array(category)),
        post: operation("Danh mục", "Tạo danh mục", category, {
          body: request(createCategory, { name: "Học tập", color: "#7063EB" }), created: true, errors: [403, 409],
        }),
      },
      "/categories/{id}": {
        get: operation("Danh mục", "Xem danh mục", category, detail),
        patch: operation("Danh mục", "Chỉnh sửa danh mục", category, {
          ...update, body: request(editCategory, { color: "#19A38B" }, true), errors: [403, 404, 409],
        }),
        delete: operation("Danh mục", "Xóa danh mục và giữ lại các công việc", object({ id, detached: count }), {
          ...detail, errors: [400, 403, 404],
        }),
      },
      "/dashboard/summary": { get: operation("Thống kê", "Tổng hợp tiến độ", object({
        total: count, todo: count, inProgress: count, done: count, overdue: count,
      })) },
    },
  });
}
