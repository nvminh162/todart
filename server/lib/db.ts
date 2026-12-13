import { MongoClient, ObjectId } from "mongodb";
import type { z } from "zod";
import type { createCategory, createTask } from "./validation";

type RecordFields = { _id: string; createdAt: Date; updatedAt: Date };
export type User = RecordFields & {
  name: string;
  email: string;
  bio: string | null;
  googleId?: string;
  passwordHash?: string;
};
export type Task = RecordFields & z.output<typeof createTask> & {
  userId: string;
  completedAt: Date | null;
};
type Category = RecordFields & z.output<typeof createCategory> & {
  userId: string;
  revision?: number;
};
type Session = { _id: string; userId: string; expiresAt: Date };
type Attempt = { _id: string; count: number; expiresAt: Date };

// Lưu ID dưới dạng chuỗi hex để JSON của Flutter và bộ lọc Mongo dùng cùng một kiểu.
export function newRecord() {
  const now = new Date();
  return { _id: new ObjectId().toHexString(), createdAt: now, updatedAt: now };
}

async function connect() {
  const url = process.env.MONGODB_URL;
  if (!url) throw new Error("Missing MONGODB_URL");
  const client = new MongoClient(url, { maxPoolSize: 5, serverSelectionTimeoutMS: 6000 });
  try {
    await client.connect();
    const db = client.db(process.env.MONGODB_DB_NAME || "todart");
    const users = db.collection<User>("users");
    const tasks = db.collection<Task>("tasks");
    const categories = db.collection<Category>("categories");
    const sessions = db.collection<Session>("sessions");
    const attempts = db.collection<Attempt>("attempts");
    // Index unique xử lý cả trường hợp hai request đăng ký đến cùng lúc.
    await Promise.all([
      users.createIndex({ email: 1 }, { unique: true }),
      users.createIndex({ googleId: 1 }, { unique: true, sparse: true }),
      tasks.createIndex({ userId: 1, createdAt: -1, _id: -1 }),
      tasks.createIndex({ userId: 1, categoryId: 1 }),
      tasks.createIndex({ userId: 1, status: 1, dueDate: 1 }),
      categories.createIndex({ userId: 1, name: 1 }, {
        unique: true, collation: { locale: "vi", strength: 2 },
      }),
      sessions.createIndex({ expiresAt: 1 }, { expireAfterSeconds: 0 }),
      attempts.createIndex({ expiresAt: 1 }, { expireAfterSeconds: 0 }),
    ]);
    return { client, db, users, tasks, categories, sessions, attempts };
  } catch (error) {
    await client.close();
    throw error;
  }
}

export type Store = Awaited<ReturnType<typeof connect>>;
const cache = globalThis as typeof globalThis & { todartConnection?: Promise<Store> };

// Dùng chung pool trong mỗi instance Vercel. Nếu kết nối đầu tiên lỗi, lần sau được thử lại.
export function database() {
  return cache.todartConnection ??= connect().catch((error) => {
    delete cache.todartConnection;
    throw error;
  });
}

export function profile(user: User) {
  const { _id: id, name, email, bio, createdAt, updatedAt } = user;
  return { id, name, email, bio, createdAt, updatedAt };
}

export function resource<T extends { _id: string; revision?: number }>(document: T) {
  const { _id: id, ...data } = document;
  delete data.revision;
  return { id, ...data };
}
