import { randomUUID } from "node:crypto";
import { CodeChallengeMethod, OAuth2Client } from "google-auth-library";
import { SignJWT, jwtVerify } from "jose";
import { NextResponse } from "next/server";
import { z } from "zod";
import { cookieOptions, login, secret, webOrigin } from "./auth";
import { database, newRecord } from "./db";
import { ApiError, body, databaseFailure, endpoint } from "./http";

const verifier = new OAuth2Client();
const flowCookie = "todart_google_flow";
const invalid = () => new ApiError(401, "INVALID_GOOGLE_LOGIN", "Google sign-in failed");

function clientId() {
  const id = process.env.GOOGLE_CLIENT_ID;
  if (!id) throw new ApiError(503, "GOOGLE_CONFIG", "Check GOOGLE_CLIENT_ID");
  return id;
}

function webClient() {
  const key = process.env.GOOGLE_CLIENT_SECRET;
  if (!key) throw new ApiError(503, "GOOGLE_CONFIG", "Check GOOGLE_CLIENT_SECRET");
  return new OAuth2Client(clientId(), key, webOrigin() + "/api/auth/callback/google");
}

// Flutter và web cùng dùng Web Client ID làm audience. SDK kiểm chữ ký, issuer và hạn.
// sub là ID Google ổn định. Không tự ghép với tài khoản mật khẩu chỉ vì trùng email.
async function googleUser(idToken: string, nonce?: string) {
  secret();
  const audience = clientId();
  const ticket = await verifier.verifyIdToken({ idToken, audience }).catch(() => { throw invalid(); });
  const claims = ticket.getPayload();
  if (!claims?.sub || !claims.email || claims.email_verified !== true ||
      !["accounts.google.com", "https://accounts.google.com"].includes(claims.iss) ||
      claims.exp <= Date.now() / 1000 ||
      (nonce && (!("nonce" in claims) || claims.nonce !== nonce))) throw invalid();

  const email = claims.email.toLowerCase();
  const { users } = await database();
  const user = await users.findOneAndUpdate({ googleId: claims.sub }, {
    $setOnInsert: {
      ...newRecord(), email, bio: null,
      name: claims.name?.trim().slice(0, 80) || email.split("@")[0],
    },
  }, { upsert: true, returnDocument: "after" });
  if (!user) throw invalid();
  return user;
}

export const mobileGoogle = endpoint(async (request) => {
  const { idToken } = z.strictObject({ idToken: z.string().min(1).max(16000) }).parse(await body(request));
  return login(await googleUser(idToken), "bearer");
});

// PKCE gắn mã Google trả về với trình duyệt khởi tạo đăng nhập, state chống CSRF.
export const beginGoogle = endpoint(async () => {
  const client = webClient();
  const { codeVerifier, codeChallenge } = await client.generateCodeVerifierAsync();
  const state = randomUUID();
  const nonce = randomUUID();
  const target = new URL(client.generateAuthUrl({
    scope: ["openid", "email", "profile"], state, prompt: "select_account",
    code_challenge: codeChallenge, code_challenge_method: CodeChallengeMethod.S256,
  }));
  target.searchParams.set("nonce", nonce);
  const flow = await new SignJWT({ state, nonce, codeVerifier })
    .setProtectedHeader({ alg: "HS256" }).setAudience("google-flow")
    .setExpirationTime("10m").sign(secret());
  const response = NextResponse.redirect(target);
  response.cookies.set(flowCookie, flow, cookieOptions(600));
  return response;
});

// Chỉ chuyển mã lỗi nội bộ về trang đăng nhập. Không chuyển tiếp code, state hay mô tả từ Google.
function retryGoogle(reason: string) {
  const target = new URL("/", webOrigin());
  target.searchParams.set("loginError", reason);
  const response = NextResponse.redirect(target, 303);
  response.cookies.set(flowCookie, "", cookieOptions(0));
  return response;
}

export const finishGoogle = endpoint(async (request) => {
  const flow = request.cookies.get(flowCookie)?.value;
  const params = request.nextUrl.searchParams;
  if (!flow) return retryGoogle("EXPIRED");
  const { payload } = await jwtVerify(flow, secret(), {
    audience: "google-flow", algorithms: ["HS256"],
  }).catch(() => ({ payload: null }));
  if (!payload) return retryGoogle("EXPIRED");
  if (payload.state !== params.get("state") ||
      typeof payload.codeVerifier !== "string" || typeof payload.nonce !== "string") throw invalid();

  // Khi người dùng hủy, Google trả error thay cho code. Không đổi token hoặc tạo phiên.
  if (params.has("error")) {
    return retryGoogle(params.get("error") === "access_denied" ? "DENIED" : "GOOGLE");
  }
  const code = params.get("code");
  if (!code) return retryGoogle("EXPIRED");
  const { tokens } = await webClient().getToken({ code, codeVerifier: payload.codeVerifier })
    .catch(() => ({ tokens: null }));
  if (!tokens?.id_token) return retryGoogle("GOOGLE");
  try {
    const user = await googleUser(tokens.id_token, payload.nonce);
    const response = await login(user, "redirect") as NextResponse;
    response.cookies.set(flowCookie, "", cookieOptions(0));
    return response;
  } catch (error) {
    const dbError = databaseFailure(error);
    if (dbError) return retryGoogle(dbError.code);
    throw error;
  }
});
