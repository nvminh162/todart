import { randomUUID } from "node:crypto";
import { SignJWT, jwtVerify, errors } from "jose";
import { NextResponse, type NextRequest } from "next/server";
import { database, profile, type Store, type User } from "./db";
import { ApiError, endpoint, ok } from "./http";

const lifetime = 7 * 24 * 3600;
const sessionCookie = "todart_session";
export const unauthorized = () => new ApiError(401, "UNAUTHORIZED", "Sign in again");

export function secret() {
  const key = process.env.AUTH_SECRET;
  if (!key || key.length < 32) throw new ApiError(503, "AUTH_CONFIG", "Check AUTH_SECRET");
  return new TextEncoder().encode(key);
}

export function webOrigin() {
  const domain = process.env.VERCEL_PROJECT_PRODUCTION_URL;
  const url = new URL(process.env.APP_URL || (domain ? "https://" + domain : "http://localhost:3000"));
  if (url.protocol !== "https:" && !["localhost", "127.0.0.1"].includes(url.hostname)) {
    throw new ApiError(503, "WEB_CONFIG", "APP_URL must use HTTPS");
  }
  return url.origin;
}

export function cookieOptions(maxAge: number) {
  return { httpOnly: true, sameSite: "lax" as const, secure: webOrigin().startsWith("https:"), path: "/", maxAge };
}

// Cookie được trình duyệt gửi tự động. Chỉ chấp nhận thao tác ghi từ đúng origin của web.
export function checkOrigin(request: NextRequest) {
  if (request.headers.get("origin") !== webOrigin()) {
    throw new ApiError(403, "BAD_ORIGIN", "Invalid request origin");
  }
}

// JWT mang ID phiên (jti). Xóa đúng phiên này khi logout để token cũ hết hiệu lực ngay.
export async function login(user: User, mode: "bearer" | "cookie" | "redirect") {
  const id = randomUUID();
  const expiresAt = new Date(Date.now() + lifetime * 1000);
  const accessToken = await new SignJWT({})
    .setProtectedHeader({ alg: "HS256" })
    .setIssuer("todart").setAudience("todart-api")
    .setSubject(user._id).setJti(id).setIssuedAt()
    .setExpirationTime(Math.floor(expiresAt.getTime() / 1000)).sign(secret());
  const { sessions } = await database();
  await sessions.insertOne({ _id: id, userId: user._id, expiresAt });
  const data = { user: profile(user), expiresAt };
  if (mode === "bearer") return ok({ ...data, accessToken });
  const response = mode === "redirect"
    ? NextResponse.redirect(webOrigin() + "/", 303)
    : NextResponse.json({ data });
  response.cookies.set(sessionCookie, accessToken, cookieOptions(lifetime));
  return response;
}

type Access = {
  request: NextRequest;
  id: string;
  userId: string;
  sessionId: string;
  store: Store;
  viaCookie: boolean;
};

export function authenticated(handler: (access: Access) => Promise<Response>) {
  return endpoint(async (request, id) => {
    const authorization = request.headers.get("authorization");
    const viaCookie = authorization === null;
    const token = viaCookie
      ? request.cookies.get(sessionCookie)?.value
      : /^Bearer ([^\s]+)$/i.exec(authorization)?.[1];
    if (!token) throw unauthorized();
    if (viaCookie && !["GET", "HEAD"].includes(request.method)) checkOrigin(request);
    try {
      const { payload } = await jwtVerify(token, secret(), {
        algorithms: ["HS256"], issuer: "todart", audience: "todart-api",
        requiredClaims: ["exp", "sub", "jti"],
      });
      const { sub: userId, jti: sessionId } = payload;
      if (!userId || !sessionId) throw unauthorized();
      const store = await database();
      const session = await store.sessions.findOne({
        _id: sessionId, userId, expiresAt: { $gt: new Date() },
      });
      if (!session) throw unauthorized();
      return handler({ request, id, userId, sessionId, store, viaCookie });
    } catch (error) {
      if (error instanceof errors.JOSEError) throw unauthorized();
      throw error;
    }
  });
}

export const logout = authenticated(async ({ store, userId, sessionId, viaCookie }) => {
  await store.sessions.deleteOne({ _id: sessionId, userId });
  const response = NextResponse.json({ data: { loggedOut: true } });
  if (viaCookie) response.cookies.set(sessionCookie, "", cookieOptions(0));
  return response;
});
