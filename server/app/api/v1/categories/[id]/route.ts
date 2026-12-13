import { authenticated } from "@/lib/auth";
import { resource } from "@/lib/db";
import { body, found, ok } from "@/lib/http";
import { editCategory } from "@/lib/validation";

export const GET = authenticated(async ({ store, userId, id }) => {
  return ok(resource(found(await store.categories.findOne({ _id: id, userId }))));
});

export const PATCH = authenticated(async ({ request, store, userId, id }) => {
  const changes = editCategory.parse(await body(request));
  const category = await store.categories.findOneAndUpdate({ _id: id, userId },
    { $set: { ...changes, updatedAt: new Date() } }, { returnDocument: "after" });
  return ok(resource(found(category)));
});

// Gỡ nhãn nhưng giữ task. Nếu một trong hai bước lỗi, Mongo hủy cả hai thay đổi.
export const DELETE = authenticated(async ({ store, userId, id }) => {
  const detached = await store.client.withSession((session) => session.withTransaction(async () => {
    found(await store.categories.findOneAndDelete({ _id: id, userId }, { session }));
    const result = await store.tasks.updateMany({ userId, categoryId: id },
      { $set: { categoryId: null, updatedAt: new Date() } }, { session });
    return result.modifiedCount;
  }));
  return ok({ id, detached });
});
