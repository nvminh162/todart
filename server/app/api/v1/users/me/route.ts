import { authenticated } from "@/lib/auth";
import { profile } from "@/lib/db";
import { body, found, ok } from "@/lib/http";
import { editProfile } from "@/lib/validation";

// API "me" luôn dùng ID từ phiên. Không cho sửa email đăng nhập hoặc định danh Google.
export const GET = authenticated(async ({ store, userId }) => {
  return ok(profile(found(await store.users.findOne({ _id: userId }))));
});

export const PATCH = authenticated(async ({ request, store, userId }) => {
  const changes = editProfile.parse(await body(request));
  const user = await store.users.findOneAndUpdate({ _id: userId },
    { $set: { ...changes, updatedAt: new Date() } }, { returnDocument: "after" });
  return ok(profile(found(user)));
});
