import { authenticated } from "@/lib/auth";
import { ok } from "@/lib/http";

// Lọc theo tài khoản trước khi tổng hợp để dashboard chỉ đếm task của người đang đăng nhập.
export const GET = authenticated(async ({ store, userId }) => {
  const count = (condition: object) => ({ $sum: { $cond: [condition, 1, 0] } });
  const [stats] = await store.tasks.aggregate([
    { $match: { userId } },
    { $group: {
      _id: null,
      total: { $sum: 1 },
      todo: count({ $eq: ["$status", "todo"] }),
      inProgress: count({ $eq: ["$status", "in_progress"] }),
      done: count({ $eq: ["$status", "done"] }),
      overdue: count({ $and: [
        { $ne: ["$status", "done"] }, { $ne: ["$dueDate", null] }, { $lt: ["$dueDate", "$$NOW"] },
      ] }),
    } },
    { $unset: "_id" },
  ]).toArray();
  return ok(stats ?? { total: 0, todo: 0, inProgress: 0, done: 0, overdue: 0 });
});
