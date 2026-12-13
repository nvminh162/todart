import type { z } from "zod";
import type { createTask, createCategory } from "@/lib/validation";

export type Profile = { id: string; name: string; email: string; bio: string | null };
export type Category = z.output<typeof createCategory> & { id: string };
// Ngày giờ trong JSON luôn ở dạng chuỗi ISO dù driver MongoDB dùng Date.
export type Draft = Omit<z.output<typeof createTask>, "dueDate"> & { dueDate: string | null };
export type Task = Draft & { id: string; createdAt: string; completedAt: string | null };
export type Status = Draft["status"];
export type Priority = Draft["priority"];
export const statuses = { todo: "Chưa làm", in_progress: "Đang làm", done: "Hoàn thành" };
export const priorities = { high: "Cao", medium: "Vừa", low: "Thấp" };
export const colors = ["#7063eb", "#e56d51", "#19a38b", "#3386e5", "#d75696", "#eea71d", "#8a94a8"];
export const blankTask: Draft = {
  title: "", description: null, priority: "medium", status: "todo", categoryId: null,
  steps: [], starred: false, dueDate: null,
};

export const messages = new Map([
  ["DENIED", "Google chưa cấp quyền. Hãy chọn lại tài khoản rồi bấm Tiếp tục."],
  ["EXPIRED", "Phiên đăng nhập đã hết hạn. Vui lòng đăng nhập lại."],
  ["GOOGLE", "Không thể hoàn tất đăng nhập với Google. Hãy thử lại."],
  ["DB_AUTH", "Máy chủ chưa đăng nhập được vào MongoDB. Kiểm tra MONGODB_URL."],
  ["DB_ACCESS", "Tài khoản MongoDB chưa có đủ quyền trên database Todart."],
  ["DB_UNAVAILABLE", "Chưa kết nối được cơ sở dữ liệu. Hãy thử lại sau."],
  ["CONFLICT", "Email hoặc tên danh mục đã được sử dụng."],
  ["INVALID_CREDENTIALS", "Email hoặc mật khẩu chưa đúng."],
  ["INVALID_INPUT", "Vui lòng kiểm tra lại nội dung đã nhập."],
  ["RATE_LIMIT", "Đã thử quá nhiều lần. Vui lòng chờ vài phút."],
  ["NOT_FOUND", "Dữ liệu đã thay đổi. Hãy tải lại trang."],
  ["BODY_TOO_LARGE", "Nội dung quá dài. Hãy rút ngắn mô tả hoặc checklist."],
]);

export class SessionExpired extends Error {}

// Cookie HttpOnly được trình duyệt tự gửi. Flutter gọi cùng API với Bearer token.
export async function api<T>(path: string, method = "GET", input?: unknown, signal?: AbortSignal) {
  const response = await fetch("/api/v1" + path, {
    method, signal, headers: input ? { "Content-Type": "application/json" } : undefined,
    body: JSON.stringify(input),
  });
  const result = await response.json();
  if (!response.ok) {
    if (response.status === 401 && result.error.code === "UNAUTHORIZED") {
      throw new SessionExpired(messages.get("EXPIRED"));
    }
    throw new Error(messages.get(result.error.code) ?? "Không thể thực hiện. Vui lòng thử lại.");
  }
  return result as { data: T; meta: { totalPages: number } };
}

// Đọc đủ các trang để không bỏ sót task trên bảng hoặc khi thống kê. Xử lý ID trùng khi có ghi đồng thời.
export async function allTasks(signal: AbortSignal) {
  const tasks = new Map<string, Task>();
  for (let page = 1; ; page++) {
    const result = await api<Task[]>("/tasks?limit=100&page=" + page, "GET", undefined, signal);
    for (const task of result.data) tasks.set(task.id, task);
    if (page >= result.meta.totalPages) return Array.from(tasks.values());
  }
}

// So sánh ngày theo lịch địa phương. toISOString() trực tiếp có thể làm lệch ngày ở Việt Nam.
export function localDate(value: string | Date) {
  const date = new Date(value);
  return new Date(date.getTime() - date.getTimezoneOffset() * 60000).toISOString().slice(0, 16);
}

export function day(value: string | Date) {
  return localDate(value).slice(0, 10);
}

export function offsetDay(from: Date, delta: number) {
  const date = new Date(from);
  date.setDate(date.getDate() + delta);
  return date;
}

export function atEndOfDay(date: Date) {
  const copy = new Date(date);
  copy.setHours(23, 59, 0, 0);
  return copy.toISOString();
}

export function overdue(task: Task, now: Date) {
  return task.status !== "done" && !!task.dueDate && Date.parse(task.dueDate) < now.getTime();
}

export function dueLabel(value: string, now: Date) {
  if (day(value) === day(now)) return "Hôm nay";
  if (day(value) === day(offsetDay(now, 1))) return "Ngày mai";
  return new Date(value).toLocaleDateString("vi-VN", {
    day: "2-digit", month: "2-digit",
    year: new Date(value).getFullYear() === now.getFullYear() ? undefined : "numeric",
  });
}
