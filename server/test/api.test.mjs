import { after, before, test } from "node:test";
import assert from "node:assert/strict";
import { createServer } from "node:http";
import { once } from "node:events";
import { readFile } from "node:fs/promises";
import { execFileSync } from "node:child_process";
import { randomBytes, generateKeyPairSync, createHash } from "node:crypto";
import { MongoMemoryReplSet } from "mongodb-memory-server-core";
import { MongoClient } from "mongodb";
import { SignJWT } from "jose";
import nock from "nock";

let mongo, client, db, app, server, origin;
const googleId = "fixture.apps.googleusercontent.com";
const { privateKey, publicKey } = generateKeyPairSync("rsa", { modulusLength: 2048 });
const password = "a-test-password";
const alice = { email: "alice@example.com", name: "Alice", password };
const bob = { email: "bob@example.com", name: "Bob", password };
let a, b, taskId, categoryId;

// Chỉ dùng replica set tạm trên loopback. Ghi đè toàn bộ cấu hình trước khi nạp Next.js.
before(async () => {
  mongo = await MongoMemoryReplSet.create({
    binary: { version: "7.0.24" },
    replSet: { count: 1, args: ["--setParameter", "enableTestCommands=1"] },
  });
  server = createServer();
  server.listen(0, "127.0.0.1");
  await once(server, "listening");
  origin = "http://127.0.0.1:" + server.address().port;
  Object.assign(process.env, {
    NODE_ENV: "production", NEXT_TELEMETRY_DISABLED: "1",
    MONGODB_URL: mongo.getUri(), MONGODB_DB_NAME: "todart_test",
    AUTH_SECRET: randomBytes(32).toString("hex"), APP_URL: origin,
    GOOGLE_CLIENT_ID: googleId, GOOGLE_CLIENT_SECRET: "test-only",
  });
  client = await new MongoClient(mongo.getUri()).connect();
  db = client.db("todart_test");
  execFileSync(process.execPath, ["node_modules/next/dist/bin/next", "build"], { stdio: "inherit" });
  const { default: next } = await import("next");
  app = next({ dev: false, hostname: "127.0.0.1", port: server.address().port });
  await app.prepare();
  server.on("request", app.getRequestHandler());
  nock.disableNetConnect();
  nock.enableNetConnect("127.0.0.1");
  nock("https://www.googleapis.com").persist().get("/oauth2/v1/certs")
    .reply(200, { test: publicKey.export({ format: "pem", type: "spki" }) }, { "cache-control": "public, max-age=3600" });
});

after(async () => {
  nock.cleanAll();
  nock.enableNetConnect();
  // Trả socket thật cho lệnh shutdown của replica set sau khi mô phỏng Google.
  nock.restore();
  server?.close();
  server?.closeAllConnections();
  await app?.close();
  await (await globalThis.todartConnection)?.client.close();
  await client?.close();
  await mongo?.stop();
});

// Gọi HTTP thật để kiểm tra cả routing, status code, hợp đồng JSON và cache.
async function api(method, path, token, input, expected = 200, headers = {}) {
  const response = await fetch(origin + "/api/v1" + path, {
    method, headers: {
      ...(token && { Authorization: "Bearer " + token }),
      ...(input !== undefined && { "Content-Type": "application/json" }), ...headers,
    }, body: typeof input === "string" ? input : JSON.stringify(input),
  });
  const result = await response.json();
  assert.equal(response.status, expected, method + " " + path + " " + (result.error?.code ?? ""));
  assert.match(response.headers.get("cache-control"), /no-store/);
  if (expected >= 400) assert.ok(result.error.code);
  else assert.ok("data" in result);
  return { ...result, cookie: response.headers.get("set-cookie") };
}

test("health, trang đăng nhập và yêu cầu xác thực", async () => {
  assert.equal((await api("GET", "/health")).data.status, "ok");
  const home = await fetch(origin);
  assert.equal(home.status, 200);
  assert.match(await home.text(), /<title>Todart/);
  for (const path of ["/users/me", "/tasks", "/categories", "/dashboard/summary"]) {
    await api("GET", path, null, undefined, 401);
  }
  await api("GET", "/tasks", "bad-token", undefined, 401);
});

test("đăng ký hai người, email duy nhất, mật khẩu băm và login", async () => {
  const first = (await api("POST", "/auth/register", null, alice)).data;
  a = first.accessToken;
  b = (await api("POST", "/auth/register", null, bob)).data.accessToken;
  assert.equal(first.user.email, alice.email);
  assert.equal(first.user.passwordHash, undefined);
  const saved = await db.collection("users").findOne({ email: alice.email });
  assert.ok(saved.passwordHash && !saved.passwordHash.includes(password));
  assert.equal(saved.password, undefined);
  await api("POST", "/auth/register", null, { ...alice, email: "ALICE@example.com" }, 409);
  await api("POST", "/auth/login", null, { email: alice.email, password: "incorrect" }, 401);
  const login = (await api("POST", "/auth/login", null, { email: alice.email, password })).data;
  assert.equal(first.user.id, login.user.id);
  assert.notEqual(login.accessToken, a);
  await api("POST", "/auth/logout", login.accessToken);
  await api("GET", "/users/me", login.accessToken, undefined, 401);
  await api("GET", "/users/me", a);
});

test("sửa profile không thể đổi chủ hoặc email", async () => {
  await api("PATCH", "/users/me", a, { email: bob.email }, 400);
  await api("PATCH", "/users/me", a, { name: "  An ", bio: "Flutter" });
  assert.equal((await api("GET", "/users/me", a)).data.name, "An");
  assert.equal((await api("GET", "/users/me", b)).data.name, bob.name);
});

test("tạo danh mục, giới hạn trùng tên riêng từng người, tạo task có hạn", async () => {
  const create = (token, name, status = 201) => api("POST", "/categories", token, { name }, status);
  categoryId = (await create(a, "Work")).data.id;
  await create(a, "work", 409);
  await create(b, "Work");
  assert.equal((await api("GET", "/categories", b)).data.length, 1);
  await api("PATCH", "/categories/" + categoryId, a, { color: "#00FF00", name: "Dự án" });
  assert.equal((await api("GET", "/categories/" + categoryId, a)).data.name, "Dự án");
  const task = (await api("POST", "/tasks", a, {
    title: " Flutter ", description: "A+B", priority: "high", categoryId,
    dueDate: "2024-01-01T07:00:00+07:00",
  }, 201)).data;
  taskId = task.id;
  assert.equal(task.status, "todo");
  assert.equal(task.title, "Flutter");
  assert.equal(task.dueDate, "2024-01-01T00:00:00.000Z");
  assert.equal((await api("GET", "/tasks/" + taskId, a)).data.id, taskId);
});

test("Bob không đọc, sửa, xóa, gắn danh mục hoặc đếm dữ liệu của Alice", async () => {
  for (const path of ["/categories/" + categoryId, "/tasks/" + taskId]) {
    await api("GET", path, b, undefined, 404);
    await api("DELETE", path, b, undefined, 404);
  }
  await api("PATCH", "/categories/" + categoryId, b, { name: "Other" }, 404);
  await api("PATCH", "/tasks/" + taskId, b, { title: "Other" }, 404);
  await api("PATCH", "/tasks/" + taskId + "/status", b, { status: "done" }, 404);
  await api("POST", "/tasks", b, { title: "Other", categoryId }, 404);
  assert.deepEqual((await api("GET", "/tasks", b)).data, []);
  assert.deepEqual((await api("GET", "/dashboard/summary", b)).data,
    { total: 0, todo: 0, inProgress: 0, done: 0, overdue: 0 });
  const other = (await api("POST", "/tasks", b, { title: "Bob" }, 201)).data;
  await api("PATCH", "/tasks/" + other.id, b, { categoryId }, 404);
  assert.equal((await api("GET", "/tasks/" + other.id, b)).data.categoryId, null);
  assert.equal((await api("GET", "/dashboard/summary", a)).data.overdue, 1);
});

test("lọc, tìm chuỗi có ký tự đặc biệt, phân trang, sort, cập nhật trạng thái", async () => {
  await api("POST", "/tasks", a, { title: "Inbox", priority: "low" }, 201);
  await api("POST", "/tasks", a, { title: "Review", status: "in_progress" }, 201);
  const list = await api("GET", "/tasks?sortBy=priority&limit=1&page=2", a);
  assert.deepEqual(list.meta, { page: 2, limit: 1, total: 3, totalPages: 3 });
  assert.equal(list.data[0].title, "Review");
  assert.equal((await api("GET", "/tasks?categoryId=none", a)).meta.total, 2);
  for (const query of ["search=a%2Bb", "search=flutter", "categoryId=" + categoryId,
    "priority=high&status=todo", "dueFrom=2023-01-01T00:00:00Z&dueTo=2025-01-01T00:00:00Z"]) {
    const result = await api("GET", "/tasks?" + query, a);
    assert.deepEqual(result.data.map((t) => t.id), [taskId]);
  }
  await api("PATCH", "/tasks/" + taskId, a, { title: "Updated", description: null });
  await api("PATCH", "/tasks/" + taskId + "/status", a, { status: "done" });
  const task = (await api("GET", "/tasks/" + taskId, a)).data;
  assert.equal(task.description, null);
  assert.equal(task.title, "Updated");
  assert.equal(task.status, "done");
  assert.deepEqual((await api("GET", "/dashboard/summary", a)).data,
    { total: 3, todo: 1, inProgress: 1, done: 1, overdue: 0 });
});

test("lỗi input và giới hạn kích thước", async () => {
  for (const data of [{ title: " " }, { title: "t", userId: "u" }, { title: "t", status: "bad" },
    { title: "t", dueDate: "today" }, { title: "t", categoryId: "1" }, "{"]) {
    await api("POST", "/tasks", a, data, 400);
  }
  await api("POST", "/tasks", a, "x".repeat(33000), 413);
  await api("POST", "/tasks", a, "text", 415, { "content-type": "text/plain" });
  await api("PATCH", "/tasks/" + taskId, a, {}, 400);
  await api("PATCH", "/tasks/" + taskId + "/status", a, { title: "Bad" }, 400);
  for (const path of ["/tasks/not-an-id", "/tasks?limit=101", "/tasks?page=0", "/tasks?sortBy=bad"]) {
    await api("GET", path, a, undefined, 400);
  }
});

test("xóa danh mục giữ lại task, xóa task và kiểm tra lại", async () => {
  assert.equal((await api("DELETE", "/categories/" + categoryId, a)).data.detached, 1);
  assert.equal((await api("GET", "/tasks/" + taskId, a)).data.categoryId, null);
  await api("DELETE", "/tasks/" + taskId, a);
  await api("GET", "/tasks/" + taskId, a, undefined, 404);
  assert.equal((await api("GET", "/tasks", b)).data.length, 1);
});

// Ký token bằng RSA tạm. Chỉ giả lập máy chủ Google, SDK thật vẫn phải kiểm chữ ký.
function googleToken(extra = {}) {
  return new SignJWT({ email: "google@example.com", email_verified: true, name: "Test",
    sub: "google-user", iss: "https://accounts.google.com", aud: googleId,
    iat: Math.floor(Date.now() / 1000), exp: Math.floor(Date.now() / 1000) + 3600, ...extra })
    .setProtectedHeader({ alg: "RS256", kid: "test" }).sign(privateKey);
}

test("Google từ Flutter kiểm chữ ký, audience, hạn, email và giữ tên tự sửa", async () => {
  const idToken = await googleToken();
  for (const bad of ["fake", idToken + "abc", await googleToken({ aud: "different" }),
    await googleToken({ exp: 100 }), await googleToken({ email_verified: false })]) {
    await api("POST", "/auth/google", null, { idToken: bad }, 401);
  }
  await api("POST", "/auth/google", null, { idToken: await googleToken({ email: alice.email, sub: "other" }) }, 409);
  const first = (await api("POST", "/auth/google", null, { idToken })).data;
  await api("PATCH", "/users/me", first.accessToken, { name: "Google Mobile" });
  const second = (await api("POST", "/auth/google", null, { idToken })).data;
  assert.equal(second.user.id, first.user.id);
  assert.equal(second.user.name, "Google Mobile");
  assert.equal((await api("GET", "/tasks", first.accessToken)).data.length, 0);
});

test("Google từ chối quyền hoặc hết phiên thì về trang đăng nhập, không tạo session", async () => {
  const before = await db.collection("sessions").countDocuments();
  const start = await fetch(origin + "/api/auth/signin/google", { redirect: "manual" });
  const params = new URL(start.headers.get("location")).searchParams;
  assert.equal(params.get("prompt"), "select_account");
  const callback = origin + "/api/auth/callback/google?error=access_denied&state=";
  const cookie = start.headers.get("set-cookie").split(";")[0];
  const options = { redirect: "manual", headers: { cookie } };
  assert.equal((await fetch(callback + "wrong", options)).status, 401);
  const url = callback + params.get("state");
  const denied = await fetch(url, options);
  assert.equal(denied.status, 303);
  assert.equal(denied.headers.get("location"), origin + "/?loginError=DENIED");
  assert.match(denied.headers.get("set-cookie"), /todart_google_flow=;.*Max-Age=0/i);
  assert.doesNotMatch(denied.headers.get("set-cookie"), /todart_session/);
  const stale = await fetch(url, { redirect: "manual" });
  assert.equal(stale.headers.get("location"), origin + "/?loginError=EXPIRED");
  assert.equal(await db.collection("sessions").countDocuments(), before);
});

test("Google web kiểm state, PKCE và nonce, dùng chung hồ sơ với mobile", async () => {
  const start = await fetch(origin + "/api/auth/signin/google", { redirect: "manual" });
  assert.equal(start.status, 307);
  const target = new URL(start.headers.get("location"));
  assert.equal(target.origin, "https://accounts.google.com");
  const params = target.searchParams;
  const callback = origin + "/api/auth/callback/google";
  assert.equal(params.get("redirect_uri"), callback);
  assert.equal(params.get("code_challenge_method"), "S256");
  const options = { headers: { cookie: start.headers.get("set-cookie").split(";")[0] }, redirect: "manual" };
  assert.equal((await fetch(callback + "?code=abc&state=wrong", options)).status, 401);
  const url = callback + "?code=abc&state=" + params.get("state");
  for (const nonce of ["wrong", params.get("nonce")]) {
    const provider = nock("https://oauth2.googleapis.com").post("/token", (body) => {
      const form = new URLSearchParams(body);
      const challenge = createHash("sha256").update(form.get("code_verifier")).digest("base64url");
      return challenge === params.get("code_challenge") && form.get("code") === "abc";
    }).reply(200, { id_token: await googleToken({ nonce }), access_token: "fixture", expires_in: 3600 });
    const result = await fetch(url, options);
    assert.ok(provider.isDone());
    if (nonce === "wrong") {
      assert.equal(result.status, 401);
      continue;
    }
    assert.equal(result.status, 303);
    assert.equal(result.headers.get("location"), origin + "/");
    const cookie = result.headers.getSetCookie().find((value) => value.startsWith("todart_session="));
    assert.match(cookie, /HttpOnly/i);
    const me = await api("GET", "/users/me", null, undefined, 200, { cookie: cookie.split(";")[0] });
    assert.equal(me.data.name, "Google Mobile");
  }
});

// Chỉ gây lỗi trên replica set tạm. Google đã cấp mã nhưng MongoDB từ chối bước lưu user.
test("callback Google báo đúng lỗi database và không cấp cookie khi lưu user thất bại", async () => {
  for (const [errorCode, reason] of [[13, "DB_ACCESS"], [18, "DB_AUTH"]]) {
    const start = await fetch(origin + "/api/auth/signin/google", { redirect: "manual" });
    const params = new URL(start.headers.get("location")).searchParams;
    const cookie = start.headers.get("set-cookie").split(";")[0];
    nock("https://oauth2.googleapis.com").post("/token").reply(200, {
      id_token: await googleToken({ nonce: params.get("nonce") }), access_token: "fixture",
    });
    await db.admin().command({
      configureFailPoint: "failCommand", mode: { times: 1 },
      data: { failCommands: ["findAndModify"], errorCode },
    });
    const response = await fetch(origin + "/api/auth/callback/google?code=test&state=" + params.get("state"),
      { headers: { cookie }, redirect: "manual" });
    assert.equal(response.status, 303);
    assert.equal(response.headers.get("location"), origin + "/?loginError=" + reason);
    assert.doesNotMatch(response.headers.get("set-cookie"), /todart_session/);
  }
});

test("cookie web, kiểm origin khi ghi, logout và session hết hạn", async () => {
  const data = { email: alice.email, password };
  const path = "/auth/login?session=cookie";
  await api("POST", path, null, data, 403, { origin: "https://other.example.com" });
  const result = await api("POST", path, null, data, 200, { origin });
  assert.equal(result.data.accessToken, undefined);
  assert.match(result.cookie, /HttpOnly/i);
  const cookie = result.cookie.split(";")[0];
  await api("PATCH", "/users/me", null, { bio: null }, 403, { cookie });
  await api("PATCH", "/users/me", null, { bio: null }, 200, { cookie, origin });
  await api("POST", "/auth/logout", null, undefined, 200, { cookie, origin });
  await api("GET", "/users/me", null, undefined, 401, { cookie });
  const { id } = (await api("GET", "/users/me", b)).data;
  await db.collection("sessions").updateMany({ userId: id }, { $set: { expiresAt: new Date(0) } });
  await api("GET", "/users/me", b, undefined, 401);
});

test("gán và xóa đồng thời không tạo liên kết mồ côi", async () => {
  const category = (await api("POST", "/categories", a, { name: "Race" }, 201)).data;
  const [created, deleted] = await Promise.all([
    fetch(origin + "/api/v1/tasks", {
      method: "POST",
      headers: { "Content-Type": "application/json", Authorization: "Bearer " + a },
      body: JSON.stringify({ title: "Concurrent", categoryId: category.id }),
    }),
    api("DELETE", "/categories/" + category.id, a),
  ]);
  assert.ok([201, 404].includes(created.status));
  assert.equal(deleted.data.detached, created.status === 201 ? 1 : 0);
  assert.equal(await db.collection("tasks").countDocuments({ categoryId: category.id }), 0);
});

test("giới hạn đăng nhập và từ chối JWT hết hạn", async () => {
  const email = "limited@example.com";
  const key = createHash("sha256").update(email).digest("hex") + ":" + Math.floor(Date.now() / 600000);
  await db.collection("attempts").insertOne({ _id: key, count: 15, expiresAt: new Date(Date.now() + 600000) });
  await api("POST", "/auth/login", null, { email, password }, 429);
  const user = await db.collection("users").findOne({ email: alice.email });
  const session = await db.collection("sessions").findOne({ userId: user._id });
  const expired = await new SignJWT({}).setProtectedHeader({ alg: "HS256" })
    .setSubject(user._id).setIssuer("todart").setAudience("todart-api").setJti(session._id)
    .setExpirationTime(1).sign(new TextEncoder().encode(process.env.AUTH_SECRET));
  await api("GET", "/users/me", expired, undefined, 401);
});

// Đọc thẳng method, URL và body của collection. Chỉ gửi tới server tạm của bộ test.
test("chạy lần lượt 19 request Postman của luồng email", async () => {
  const collection = JSON.parse(await readFile("Todart.postman_collection.json", "utf8"));
  const vars = { baseUrl: origin, email: "collection@example.com", password };
  const render = (text) => text.replace(/{{(\w+)}}/g, (_, name) => {
    assert.ok(vars[name], name);
    return vars[name];
  });
  const items = collection.item.slice(0, 5).flatMap((group) => group.item);
  assert.equal(items.length, 19);
  for (const { name, request } of items) {
    const url = new URL(render(request.url));
    assert.equal(url.origin, origin);
    const headers = Object.fromEntries(request.header.map((h) => [h.key, h.value]));
    if (!request.auth) headers.Authorization = "Bearer " + vars.accessToken;
    const response = await fetch(url, {
      method: request.method, headers, body: request.body && render(request.body.raw),
    });
    assert.ok(response.ok, name + " HTTP " + response.status);
    const { data } = await response.json();
    if (data.accessToken) vars.accessToken = data.accessToken;
    if (name === "Create category") vars.categoryId = data.id;
    if (name === "Create task") vars.taskId = data.id;
    if (name === "Search, filter and sort") assert.equal(data[0].id, vars.taskId);
  }
});

test("checklist, đánh dấu, thời điểm hoàn thành và tương thích dữ liệu cũ", async () => {
  const steps = [{ title: "Đọc tài liệu", done: false }];
  const task = (await api("POST", "/tasks", a, { title: "Study", steps, starred: true }, 201)).data;
  const path = "/tasks/" + task.id;
  assert.deepEqual(task.steps, steps);
  assert.equal(task.completedAt, null);
  assert.equal((await api("GET", "/tasks?starred=true&status=open&search=" + encodeURIComponent("tài liệu"), a)).meta.total, 1);
  const done = (await api("PATCH", path + "/status", a, { status: "done" })).data;
  assert.ok(Date.parse(done.completedAt));
  const edited = (await api("PATCH", path, a, { title: "$title", status: "done", starred: false,
    steps: [{ title: "$title", done: true }] })).data;
  assert.equal(edited.title, "$title");
  assert.equal(edited.completedAt, done.completedAt);
  assert.equal(edited.steps[0].title, "$title");
  assert.equal((await api("PATCH", path, a, { status: "in_progress" })).data.completedAt, null);
  for (const changes of [{ starred: "yes" }, { steps: [{ done: true, title: "" }] },
    { completedAt: null }, { steps: Array(31).fill(steps[0]) }]) {
    await api("PATCH", path, a, changes, 400);
  }
  await db.collection("tasks").updateOne({ _id: task.id }, { $unset: { steps: "", starred: "", completedAt: "" } });
  const old = (await api("GET", path, a)).data;
  assert.equal(old.starred, false);
  assert.deepEqual(old.steps, []);
  assert.equal(old.completedAt, null);
});

test("OpenAPI khớp với 19 thao tác REST trong Postman", async () => {
  const doc = await (await fetch(origin + "/api/openapi.json")).json();
  assert.equal(doc.openapi, "3.1.0");
  assert.equal(doc.servers[0].url, "/api/v1");
  const spec = Object.entries(doc.paths).flatMap(([path, methods]) =>
    Object.keys(methods).map((method) => method.toUpperCase() + " " + path));
  const postman = JSON.parse(await readFile("Todart.postman_collection.json", "utf8"));
  const prefix = "{{baseUrl}}/api/v1";
  const requests = postman.item.flatMap((group) => group.item.map(({ request }) => request))
    .filter(({ url }) => url.startsWith(prefix))
    .map(({ method, url }) => method + " " + url.slice(prefix.length).split("?")[0].replace(/{{(task|category)Id}}/g, "{id}"));
  assert.equal(spec.length, 19);
  assert.deepEqual(new Set(spec), new Set(requests));
  assert.deepEqual(doc.paths["/auth/login"].post.security, []);
  assert.ok(doc.paths["/tasks"].get.responses[401]);
  assert.equal(doc.paths["/tasks"].get.parameters.find((p) => p.name === "limit").schema.default, 20);
});

if (process.env.TEST_BROWSER) {
  test("thao tác Todart trên trình duyệt desktop và điện thoại", async () => {
    const { checkWorkspace } = await import("./browser.mjs");
    await checkWorkspace(origin);
  });
}
