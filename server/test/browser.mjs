import assert from "node:assert/strict";
import { chromium } from "playwright-core";
import { join } from "node:path";

// Dùng chung cookie với app, rồi kiểm tra Swagger tự gửi JWT cho các lần gọi tiếp theo.
async function checkSwagger(context, origin) {
  const tab = await context.newPage();
  tab.setDefaultTimeout(8000);
  await tab.goto(origin + "/swagger");
  await tab.locator(".opblock").first().waitFor();
  assert.equal(await tab.locator(".opblock").count(), 19);
  if (process.env.UI_CAPTURES) {
    await tab.screenshot({ path: join(process.env.UI_CAPTURES, "todart-swagger.png") });
  }
  async function execute(summary, path, body) {
    const block = tab.locator(".opblock").filter({ has: tab.getByText(summary, { exact: true }) });
    await block.locator(".opblock-summary-control").click();
    if (body) await block.locator("textarea").first().fill(JSON.stringify(body));
    const response = tab.waitForResponse((res) => new URL(res.url()).pathname === "/api/v1" + path);
    await block.locator("button.execute").click();
    await block.locator(".live-responses-table").waitFor();
    return response;
  }
  const profile = await execute("Xem tài khoản hiện tại", "/users/me");
  assert.equal((await profile.json()).data.email, "web@example.com");
  const login = await execute("Đăng nhập bằng email", "/auth/login", {
    email: "web@example.com", password: "browser-test-only",
  });
  assert.equal(login.status(), 200);
  const task = await execute("Tạo công việc", "/tasks");
  assert.equal(task.status(), 201);
  assert.ok(task.request().headers().authorization?.startsWith("Bearer "));
  const tasks = await execute("Tìm kiếm, lọc và phân trang", "/tasks");
  assert.equal(tasks.status(), 200);
  const logout = await execute("Hủy phiên hiện tại", "/auth/logout");
  assert.equal(logout.status(), 200);
  await tab.close();
}

// Chạy với một profile Chrome tạm và server do test tạo, không dùng cookie hoặc tài khoản thật.
export async function checkWorkspace(origin) {
  const browser = await chromium.launch({ channel: "chrome", headless: true });
  const context = await browser.newContext({ viewport: { width: 1440, height: 950 }, timezoneId: "Asia/Ho_Chi_Minh" });
  const page = await context.newPage();
  const errors = [];
  page.on("pageerror", (error) => errors.push(error.message));
  page.setDefaultTimeout(6500);
  const button = (name) => page.getByRole("button", { name, exact: true });
  const modal = page.locator("dialog");
  async function capture(name) {
    await page.evaluate(() => document.fonts.ready);
    await page.evaluate(() => Promise.all(document.getAnimations().map((animation) => animation.finished.catch(() => {}))));
    if (process.env.UI_CAPTURES) {
      await page.screenshot({ path: join(process.env.UI_CAPTURES, "todart-" + name + ".png") });
    }
    assert.ok(await page.evaluate(() => document.documentElement.scrollWidth <= window.innerWidth), name);
  }
  async function save() {
    await modal.locator("button.primary").click();
    await modal.waitFor({ state: "detached" });
  }
  try {
    await page.goto(origin);
    await button("Đăng ký ngay").waitFor();
    assert.equal(await page.getByRole("link", { name: "Tiếp tục với Google" }).getAttribute("href"), "/api/auth/signin/google");
    await capture("login");
    await button("Đăng ký ngay").click();
    await page.locator("input[name=name]").fill("Minh Nguyễn");
    await page.locator("input[name=email]").fill("web@example.com");
    await page.locator("input[name=password]").fill("browser-test-only");
    await button("Đăng ký").click();
    await page.locator(".empty-symbol").waitFor();
    await capture("empty");
    await page.getByTitle("Thêm danh mục").click();
    await modal.locator("input[name=name]").fill("Dự án");
    await save();
    await page.locator(".topbar .add").click();
    await modal.locator("input[name=title]").fill("Hoàn thiện màn hình đăng nhập");
    await modal.locator("select[name=categoryId]").selectOption({ label: "Dự án" });
    await modal.locator("select[name=priority]").selectOption("high");
    await modal.locator("input[type=date]").fill(await page.evaluate(() => new Date().toLocaleDateString("sv-SE")));
    await modal.getByPlaceholder("Thêm bước nhỏ...").fill("Kiểm tra OAuth");
    await modal.getByTitle("Đánh dấu sao").click();
    await capture("editor");
    await save();
    await page.locator(".task .star.marked").waitFor();
    await page.reload();
    await page.locator(".task-name").click();
    await modal.getByRole("checkbox").check();
    await save();
    await page.getByText("1/1", { exact: true }).waitFor();
    await page.locator(".complete").click();
    await page.locator(".task.done").waitFor();
    await page.locator(".complete").click();
    await page.locator(".task:not(.done)").waitFor();

    // Thêm dữ liệu đa dạng thông qua API cùng cookie của trình duyệt.
    const add = async (path, data) => {
      const result = await page.request.post(origin + "/api/v1/" + path, { data, headers: { Origin: origin } });
      assert.equal(result.status(), 201);
      return (await result.json()).data;
    };
    const school = await add("categories", { name: "Học tập", color: "#3489de" });
    const personal = await add("categories", { name: "Cá nhân", color: "#1fa779" });
    const titles = ["Đọc 20 trang sách", "Luyện tập Dart Collections", "Chạy bộ 30 phút", "Viết test cho backend", "Chuẩn bị bài thuyết trình"];
    for (const [index, title] of titles.entries()) {
      await add("tasks", { title, status: ["done", "in_progress", "todo"][index % 3],
        priority: ["low", "medium", "high"][index % 3], categoryId: index % 2 ? school.id : personal.id,
        dueDate: new Date(Date.now() + (index - 1) * 86400000).toISOString(), starred: index === 4 });
    }
    await page.getByTitle("Tải lại").click();
    await page.locator(".task").nth(5).waitFor();
    await capture("list");
    await page.locator("nav").getByText("7 ngày tới").click();
    await page.locator(".week button").nth(6).click();
    assert.equal(await page.locator(".task").count(), 0);
    await page.locator(".topbar .add").click();
    const nextWeek = await page.evaluate(() => {
      const date = new Date();
      date.setDate(date.getDate() + 6);
      return date.toLocaleDateString("sv-SE");
    });
    assert.equal(await modal.locator("input[type=date]").inputValue(), nextWeek);
    await page.keyboard.press("Escape");
    await page.locator("nav").getByText("Tất cả công việc").click();
    const search = page.getByRole("searchbox");
    await search.fill("OAuth");
    assert.equal(await page.locator(".task").count(), 1);
    await search.fill("");
    await page.getByLabel("Lọc ưu tiên").selectOption("high");
    assert.equal(await page.locator(".task").count(), 2);
    await page.getByLabel("Lọc ưu tiên").selectOption("");
    await button("Bảng").click();
    await capture("board");
    await page.locator(".board .task").filter({ hasText: "Hoàn thiện" }).dragTo(page.locator(".board section").last());
    await page.locator(".task.done").filter({ hasText: "Hoàn thiện" }).waitFor();
    await button("Danh sách").click();
    await page.locator("nav").getByText("Thống kê").click();
    await page.locator(".bars").waitFor();
    await capture("stats");
    await page.locator("nav").getByText("Tất cả công việc").click();
    await page.setViewportSize({ width: 390, height: 844 });
    await capture("mobile");
    await page.locator(".theme-switch").click();
    await page.locator(".dark").waitFor();
    await capture("dark");
    await page.locator(".task-name").first().click();
    await modal.getByTitle("Xóa", { exact: true }).click();
    await button("Xác nhận xóa").click();
    await modal.waitFor({ state: "detached" });
    assert.equal(await page.locator(".task").count(), 5);
    await button("Mở menu").click();
    await page.getByTitle("Sửa danh mục Dự án").click();
    await modal.getByTitle("Xóa", { exact: true }).click();
    await button("Xác nhận xóa").click();
    await modal.waitFor({ state: "detached" });
    assert.equal(await page.locator(".task").count(), 5);
    await button("Mở menu").click();
    await page.locator(".account").click();
    await modal.locator("input[name=name]").fill("An");
    await save();
    await button("Mở menu").click();
    await page.locator(".account").filter({ hasText: "An" }).click();
    await checkSwagger(page.context(), origin);
    await button("Đăng xuất").click();
    await button("Đăng ký ngay").waitFor();
    assert.deepEqual(errors, []);
  } catch (error) {
    console.error(errors, (await page.locator("body").innerText()).slice(-600));
    await capture("failure");
    throw error;
  } finally {
    await browser.close();
  }
}
