import { authenticated } from "@/lib/auth";
import { newRecord, resource } from "@/lib/db";
import { body, ok } from "@/lib/http";
import { createCategory } from "@/lib/validation";

export const GET = authenticated(async ({ store, userId }) => {
  const categories = await store.categories.find({ userId }).sort({ name: 1 }).toArray();
  return ok(categories.map(resource));
});

export const POST = authenticated(async ({ request, store, userId }) => {
  const category = { ...newRecord(), ...createCategory.parse(await body(request)), userId };
  await store.categories.insertOne(category);
  return ok(resource(category), 201);
});
