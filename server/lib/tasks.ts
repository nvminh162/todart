import type { ClientSession, Filter, Document } from "mongodb";
import { authenticated } from "./auth";
import { newRecord, resource, type Store, type Task } from "./db";
import { body, found, ok } from "./http";
import { createTask, editStatus, editTask, taskQuery } from "./validation";

// Document cũ chưa có checklist hoặc dấu sao. Bổ sung mặc định khi đọc để khỏi phải migration.
function taskView(task: Task) {
  return { ...resource(task), steps: task.steps ?? [], starred: task.starred ?? false,
    completedAt: task.completedAt ?? null };
}

// Khi gắn danh mục, ghi lên cùng document với thao tác xóa để Mongo phát hiện xung đột.
// Transaction bảo đảm không để lại task trỏ đến danh mục đã bị xóa đồng thời.
async function withCategory<T>(
  store: Store, userId: string, categoryId: string | null | undefined,
  write: (session?: ClientSession) => Promise<T>,
) {
  if (!categoryId) return write();
  return store.client.withSession((session) => session.withTransaction(async () => {
    found(await store.categories.findOneAndUpdate(
      { _id: categoryId, userId }, { $inc: { revision: 1 } }, { session },
    ));
    return write(session);
  }));
}

export const addTask = authenticated(async ({ request, store, userId }) => {
  const data = createTask.parse(await body(request));
  const task = { ...newRecord(), ...data, userId, completedAt: data.status === "done" ? new Date() : null };
  await withCategory(store, userId, task.categoryId,
    (session) => store.tasks.insertOne(task, { session }));
  return ok(taskView(task), 201);
});

export const getTask = authenticated(async ({ store, id, userId }) => {
  return ok(taskView(found(await store.tasks.findOne({ _id: id, userId }))));
});

export function changeTask(statusOnly = false) {
  return authenticated(async ({ request, store, id, userId }) => {
    const input = await body(request);
    const changes: Partial<Task> = statusOnly ? editStatus.parse(input) : editTask.parse(input);
    // Cập nhật nguyên tử, giữ mốc hoàn thành khi sửa việc đã xong. $literal bảo vệ title bắt đầu bằng $.
    const update: Document = { updatedAt: "$$NOW" };
    for (const [key, value] of Object.entries(changes)) update[key] = { $literal: value };
    if (changes.status) {
      update.completedAt = changes.status === "done" ? { $ifNull: ["$completedAt", "$$NOW"] } : null;
    }
    const task = await withCategory(store, userId, changes.categoryId, async (session) =>
      found(await store.tasks.findOneAndUpdate({ _id: id, userId },
        [{ $set: update }], { returnDocument: "after", session })));
    return ok(taskView(task));
  });
}

export const removeTask = authenticated(async ({ store, id, userId }) => {
  found(await store.tasks.findOneAndDelete({ _id: id, userId }));
  return ok({ id });
});

export const listTasks = authenticated(async ({ store, request, userId }) => {
  const query = taskQuery.parse(Object.fromEntries(request.nextUrl.searchParams));
  const { search, status, priority, categoryId, dueFrom, dueTo, page, limit, sortBy, order } = query;
  const filter: Filter<Task> = { userId };
  if (status) filter.status = status === "open" ? { $ne: "done" } : status;
  if (query.starred) filter.starred = query.starred === "true" ? true : { $ne: true };
  if (priority) filter.priority = priority;
  if (categoryId) filter.categoryId = categoryId === "none" ? null : categoryId;
  if (dueFrom || dueTo) {
    filter.dueDate = { ...(dueFrom && { $gte: dueFrom }), ...(dueTo && { $lte: dueTo }) };
  }
  if (search) {
    // Người dùng tìm chuỗi nguyên văn, kể cả khi nhập ký tự đặc biệt như dấu + hay (.
    const text = new RegExp(search.replace(/[.*+?^${}()|[\]\\]/g, "\\$&"), "i");
    filter.$or = [{ title: text }, { description: text }, { "steps.title": text }];
  }

  const direction = order === "asc" ? 1 : -1;
  const pipeline: Document[] = [{ $match: filter }];
  // Xếp theo độ ưu tiên thực tế, thêm _id làm tiêu chí phụ để thứ tự phân trang ổn định.
  if (sortBy === "priority") {
    pipeline.push({ $set: { rank: { $indexOfArray: [["low", "medium", "high"], "$priority"] } } });
  }
  pipeline.push(
    { $sort: { [sortBy === "priority" ? "rank" : sortBy]: direction, _id: direction } },
    { $skip: (page - 1) * limit }, { $limit: limit }, { $unset: "rank" },
  );
  const [items, total] = await Promise.all([
    store.tasks.aggregate<Task>(pipeline).toArray(), store.tasks.countDocuments(filter),
  ]);
  return ok(items.map(taskView), 200, { page, limit, total, totalPages: Math.ceil(total / limit) });
});
