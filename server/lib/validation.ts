import { z } from "zod";

// Chỉ chấp nhận ID MongoDB dạng chuỗi hex. Tránh đưa thẳng object của client vào bộ lọc.
export const objectId = z.string().regex(/^[a-fA-F\d]{24}$/).toLowerCase();
const title = z.string().trim().min(1).max(160);
const status = z.enum(["todo", "in_progress", "done"]);
const priority = z.enum(["low", "medium", "high"]);
const date = z.iso.datetime({ offset: true }).transform((value) => new Date(value));
const nonempty = (value: object) => Object.keys(value).length > 0;
// Các bước nhỏ thuộc về một task nên được lưu cùng document và cập nhật nguyên danh sách.
const steps = z.array(z.strictObject({
  title: z.string().trim().min(1).max(160),
  done: z.boolean(),
})).max(30);

// strictObject từ chối cả userId, createdAt... Chủ sở hữu luôn lấy từ phiên đăng nhập.
const taskFields = {
  title,
  description: z.string().trim().max(4000).nullable(),
  status,
  priority,
  categoryId: objectId.nullable(),
  dueDate: date.nullable(),
  starred: z.boolean(),
  steps,
};

export const createTask = z.strictObject({
  title,
  description: taskFields.description.default(null),
  status: status.default("todo"),
  priority: priority.default("medium"),
  categoryId: taskFields.categoryId.default(null),
  dueDate: taskFields.dueDate.default(null),
  starred: taskFields.starred.default(false),
  steps: steps.default([]),
});

// PATCH bỏ qua field vắng mặt. Gửi null để gỡ hạn, mô tả hoặc danh mục.
export const editTask = z.strictObject(taskFields).partial().refine(nonempty);
export const editStatus = z.strictObject({ status });
export const taskQuery = z.strictObject({
  search: z.string().trim().max(100).optional(),
  status: z.union([status, z.literal("open")]).optional(),
  starred: z.enum(["true", "false"]).optional(),
  priority: priority.optional(),
  categoryId: z.union([objectId, z.literal("none")]).optional(),
  dueFrom: date.optional(),
  dueTo: date.optional(),
  sortBy: z.enum(["createdAt", "updatedAt", "dueDate", "priority", "title"]).default("createdAt"),
  order: z.enum(["asc", "desc"]).default("desc"),
  page: z.coerce.number().int().min(1).max(100000).default(1),
  limit: z.coerce.number().int().min(1).max(100).default(20),
}).refine(({ dueFrom, dueTo }) => !dueFrom || !dueTo || dueFrom <= dueTo);

const categoryFields = {
  name: z.string().trim().min(1).max(60),
  color: z.string().regex(/^#[0-9a-fA-F]{6}$/),
};

export const createCategory = z.strictObject({
  ...categoryFields,
  color: categoryFields.color.default("#2563EB"),
});
export const editCategory = z.strictObject(categoryFields).partial().refine(nonempty);

export const displayName = z.string().trim().min(1).max(80);
export const credentials = z.strictObject({
  email: z.string().trim().toLowerCase().pipe(z.email().max(254)),
  password: z.string().min(8).max(128),
});
export const registration = credentials.extend({ name: displayName });
export const googleLogin = z.strictObject({ idToken: z.string().min(1).max(16000) });
export const editProfile = z.strictObject({
  name: displayName.optional(),
  bio: z.string().trim().max(300).nullable().optional(),
}).refine(nonempty);
