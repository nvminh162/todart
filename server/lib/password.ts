import { createHash, randomBytes, scrypt, timingSafeEqual } from "node:crypto";
import { z } from "zod";
import { checkOrigin, login, secret } from "./auth";
import { database, newRecord } from "./db";
import { ApiError, body, endpoint } from "./http";
import { displayName } from "./validation";

const credentials = z.strictObject({
  email: z.string().trim().toLowerCase().pipe(z.email().max(254)),
  password: z.string().min(8).max(128),
});
const registration = credentials.extend({ name: displayName });

// Salt riêng cho từng tài khoản. scrypt bất đồng bộ tránh chặn event loop của Node.js.
function derive(password: string, salt: string) {
  return new Promise<Buffer>((resolve, reject) => {
    scrypt(password, salt, 64, { N: 32768, r: 8, p: 3, maxmem: 64 * 1024 * 1024 },
      (error, key) => error ? reject(error) : resolve(key));
  });
}

// Hạn chế số lần thử theo email trong 10 phút, dùng chung giữa các instance Vercel.
async function limitAttempts(email: string) {
  const { attempts } = await database();
  const windowMs = 600000;
  const bucket = Math.floor(Date.now() / windowMs);
  const key = createHash("sha256").update(email).digest("hex") + ":" + bucket;
  const result = await attempts.findOneAndUpdate({ _id: key }, {
    $inc: { count: 1 }, $setOnInsert: { expiresAt: new Date((bucket + 1) * windowMs) },
  }, { upsert: true, returnDocument: "after" });
  if (result && result.count > 15) {
    throw new ApiError(429, "RATE_LIMIT", "Try again later");
  }
}

export function passwordAuth(register: boolean) {
  return endpoint(async (request) => {
    const mode = request.nextUrl.searchParams.get("session") === "cookie" ? "cookie" : "bearer";
    if (mode === "cookie") checkOrigin(request);
    secret();
    const input = await body(request);
    const data = register ? registration.parse(input) : credentials.parse(input);
    const { email, password } = data;
    await limitAttempts(email);
    const { users } = await database();
    if ("name" in data && typeof data.name === "string") {
      const name = data.name;
      const salt = randomBytes(16).toString("hex");
      const hash = await derive(password, salt);
      const user = { ...newRecord(), email, name, bio: null, passwordHash: salt + ":" + hash.toString("hex") };
      await users.insertOne(user);
      return login(user, mode);
    }

    // Cùng chi phí băm và thông báo lỗi khi email không tồn tại hoặc chỉ dùng Google.
    const user = await users.findOne({ email });
    const [salt, hash] = user?.passwordHash?.split(":") ?? ["dummy", ""];
    const supplied = await derive(password, salt);
    if (!user || !hash || !timingSafeEqual(supplied, Buffer.from(hash, "hex"))) {
      throw new ApiError(401, "INVALID_CREDENTIALS", "Invalid email or password");
    }
    return login(user, mode);
  });
}
