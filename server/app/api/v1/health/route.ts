import { database } from "@/lib/db";
import { endpoint, ok } from "@/lib/http";

export const GET = endpoint(async () => {
  const { db } = await database();
  await db.command({ ping: 1 });
  return ok({ status: "ok" });
});
