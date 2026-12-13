# Todart API

Next.js App Router, TypeScript, MongoDB Atlas và Bun. Web và Flutter dùng chung REST API tại `/api/v1`. Web lưu phiên qua cookie HttpOnly. Dữ liệu công việc và danh mục thuộc về từng tài khoản.

## Dùng Todart trên web

- Đăng nhập rồi bấm **Thêm công việc**. Điền mô tả, ngày giờ, ưu tiên, trạng thái, danh mục hoặc các bước nhỏ. Bấm vào tiêu đề để sửa, nhân bản hoặc xóa có xác nhận.
- Chọn **Hôm nay**, **7 ngày tới** (tính từ hôm nay), **Đã đánh dấu**, **Quá hạn** hoặc **Đã hoàn thành**. Chọn một ngày trong tuần để xem và thêm việc có hạn vào ngày đó. Bấm lại ngày đã chọn để bỏ lọc.
- Chuyển giữa **Danh sách** và **Bảng**. Kéo thẻ sang cột mới hoặc bấm nhãn trạng thái. Nhấn `/` hoặc `Ctrl+K` để tìm trong tên, ghi chú và checklist của mục đang xem.
- Mở **Thống kê** để xem tiến độ theo danh mục và số việc hoàn thành trong 7 ngày qua. Ngày được tính theo múi giờ trình duyệt. Việc cũ thiếu mốc hoàn thành chỉ được tính vào tổng.
- Chọn tên ở cuối thanh bên để sửa hồ sơ hoặc đăng xuất. Dùng nút mặt trăng để đổi giao diện. Chỉ lựa chọn giao diện sáng/tối và kiểu danh sách được lưu trên trình duyệt.
- Web đọc lần lượt các trang API, tối đa 100 việc mỗi request, rồi lọc trên máy để bảng và biểu đồ tính đủ dữ liệu. Thiết kế này dành cho danh sách cá nhân. Tải lại nếu vừa sửa dữ liệu ở thiết bị khác.

## Chạy trên Windows

Trong `D:\Projects\todart\server`, giữ file `.env` đang có. Chỉ sao chép mẫu nếu chưa có file.

```powershell
Set-Location 'D:\Projects\todart\server'
if (-not (Test-Path .env)) { Copy-Item .env.example .env }
bun install --frozen-lockfile
node -e "console.log(require('node:crypto').randomBytes(32).toString('hex'))"
```

Dán kết quả ngẫu nhiên của lệnh cuối vào `AUTH_SECRET`. Không gửi giá trị này qua chat hoặc đưa vào Git.

| Biến trong .env | Giá trị |
| --- | --- |
| MONGODB_URL | URI driver do Atlas cấp, dùng database user riêng. Mã hóa phần mật khẩu theo URL nếu có ký tự đặc biệt. |
| MONGODB_DB_NAME | `todart` là mặc định. Dùng `todart_dev` khi cần tách môi trường local. |
| AUTH_SECRET | Khóa riêng của server, tối thiểu 32 ký tự. Đổi khóa sẽ làm các phiên cũ mất hiệu lực. |
| APP_URL | `http://localhost:3000` khi chạy web local. Trên Vercel dùng origin HTTPS chính xác của project. |
| GOOGLE_CLIENT_ID | Client ID loại Web application. Có thể để trống nếu chỉ thử email. |
| GOOGLE_CLIENT_SECRET | Client secret loại Web application. Chỉ đặt trên server. |

Nhiều ứng dụng có thể dùng chung cluster. Server gọi `client.db(MONGODB_DB_NAME)` nên tên trong biến này được ưu tiên kể cả khi URI có đường dẫn database khác. Cấp [quyền Atlas](https://www.mongodb.com/docs/atlas/security-add-mongodb-users/) `readWrite` riêng trên database được chọn và cấu hình Network Access cho máy chạy server. Đổi mật khẩu Atlas nếu URI đã xuất hiện trong ảnh hoặc log chia sẻ.

Backend tự tạo index cho `users`, `sessions`, `attempts`, `tasks`, `categories` khi kết nối lần đầu. Cần MongoDB hỗ trợ transaction (Atlas hoặc replica set). Không cần migration hay tài khoản demo cố định.

```powershell
bun run dev
```

Mở [Todart](http://localhost:3000/) hoặc [health](http://localhost:3000/api/v1/health). Nếu thay đổi biến môi trường hãy khởi động lại server. Để dùng cookie, mở trang đúng origin trong APP_URL.

## Google và Flutter

1. Tạo OAuth client loại Web application trong Google Cloud, cấu hình consent screen và thêm test users nếu dùng chế độ Testing.
2. Đăng ký chính xác callback local `http://localhost:3000/api/auth/callback/google`. Trên Vercel thêm cùng đường dẫn sau domain HTTPS thật. Web bắt đầu ở `/api/auth/signin/google`, dùng state, PKCE và nonce. Xem [Google OAuth cho web](https://developers.google.com/identity/protocols/oauth2/web-server).
3. Cho Android, tạo thêm OAuth client Android với package `com.fluttermastery.todo_app` và SHA-1 của khóa ký tương ứng. Flutter dùng Web Client ID làm `serverClientId`. Gửi ID token qua `POST /api/v1/auth/google` với JSON `{"idToken":"..."}`. Không gửi Google access token, email tự nhập hay client secret. Backend [xác minh Google ID token](https://developers.google.com/identity/gsi/web/guides/verify-google-id-token) rồi dùng `sub` để nhận diện người dùng.
4. Google trên web và Flutter dùng chung hồ sơ. Khi email trùng tài khoản mật khẩu có sẵn, API trả 409 để tránh tự liên kết hai danh tính. Dùng phương thức đã đăng ký. Nếu muốn thử cả hai phương thức, dùng hai email khác nhau.

Đăng nhập mobile trả `data.accessToken`, `data.expiresAt` và `data.user`. Lưu JWT trong secure storage và gửi header `Authorization: Bearer ...`. Phiên có hạn 7 ngày. Gặp 401 thì đăng nhập lại. Logout chỉ hủy phiên hiện tại. Web dùng cookie HttpOnly và kiểm tra Origin khi ghi. Với đăng nhập hoặc đăng ký bằng email trên web, thêm `?session=cookie`.

Khi thử Flutter qua Samsung RDB, lấy serial có trạng thái `device` từ `adb devices -l`. Nếu phiên đó hỗ trợ reverse, chạy `adb -s $androidDeviceId reverse tcp:3000 tcp:3000` rồi dùng `http://127.0.0.1:3000/api/v1` trong bản debug. Có thể dùng luôn HTTPS Vercel cho điện thoại.

## Thử API bằng Swagger UI

Mở [Swagger UI](http://localhost:3000/swagger) khi server đang chạy. Trên Vercel, mở `/swagger` ngay trên tên miền đã deploy. Tải [OpenAPI JSON](http://localhost:3000/api/openapi.json) nếu cần import sang công cụ khác.

1. Mở `GET /health` và bấm **Execute** để kiểm tra kết nối MongoDB.
2. Nếu đã đăng nhập Todart trên cùng trình duyệt và cùng địa chỉ web, gọi ngay `GET /users/me`. Đăng nhập Google qua nút **Mở Todart** rồi quay lại tab Swagger.
3. Với email và mật khẩu, mở `POST /auth/login` hoặc `POST /auth/register`, nhập thông tin và bấm **Execute**. Ở chế độ `bearer` mặc định, Swagger tự dùng token cho các lệnh sau trong tab. Tải lại trang để bỏ token. Nếu đã có phiên web, trình duyệt vẫn gửi cookie.
4. Thử `POST /tasks` với nội dung mẫu, rồi `GET /tasks`. Sao chép `data.id` từ kết quả tạo để thử `PATCH /tasks/{id}/status` hoặc `DELETE /tasks/{id}`.

Swagger gọi API thật. Dùng tài khoản thử nghiệm khi sửa hoặc xóa dữ liệu. Tránh chia sẻ ảnh hoặc lệnh curl có mật khẩu, cookie hay token.

## API và Postman

Import [Todart.postman_collection.json](Todart.postman_collection.json). Biến `baseUrl` là origin, mặc định `http://localhost:3000`. Các nhóm 01–05 tạo email ngẫu nhiên và tự lưu token, taskId, categoryId. Chỉ chạy trên database dev vì tài khoản được giữ lại. Nhóm 06 dùng riêng cho Google. Web cần mở trình duyệt để duyệt consent. Không xuất lại collection kèm thông tin phiên thật.

| Method | Đường dẫn tương đối với /api/v1 | Chức năng |
| --- | --- | --- |
| GET | /health | Ping database |
| POST | /auth/register, /auth/login | Email và mật khẩu 8–128 ký tự. Đăng ký cần thêm name. |
| POST | /auth/google, /auth/logout | Google mobile, hủy phiên |
| GET, PATCH | /users/me | Hồ sơ, sửa name và bio. Client dùng icon mặc định. |
| GET, POST | /categories | Danh sách, tạo với name và color dạng #RRGGBB |
| GET, PATCH, DELETE | /categories/:id | Xem, sửa, xóa và gỡ danh mục khỏi task trong một transaction |
| GET, POST | /tasks | Danh sách, tạo task với title bắt buộc |
| GET, PATCH, DELETE | /tasks/:id | Chi tiết, sửa, xóa |
| PATCH | /tasks/:id/status | Chỉ nhận status |
| GET | /dashboard/summary | total, todo, inProgress, done, overdue |

Task có `title`, `description`, `categoryId`, `dueDate`, `status` (todo, in_progress, done), `priority` (low, medium, high). Gửi null để xóa mô tả, hạn hoặc danh mục. Ngày giờ ISO 8601 có múi giờ. API trả UTC, ID chuỗi hex và thời điểm createdAt/updatedAt. Server lấy userId từ phiên.

Task có thêm `starred` (mặc định false), `steps` (tối đa 30 bước, mỗi bước gồm title và done), `completedAt` (server quản lý). PATCH thay thế cả mảng steps khi gửi trường này. Khi mở lại việc, completedAt trở về null. GET /tasks hỗ trợ `starred=true|false` và `status=open` để lấy việc chưa hoàn thành.

Ví dụ tìm và phân trang theo độ ưu tiên giảm dần

```http
GET /api/v1/tasks?search=Flutter&status=todo&sortBy=priority&order=desc&page=1&limit=20
```

Các bộ lọc khác gồm priority, categoryId (hoặc none), dueFrom, dueTo. sortBy hỗ trợ createdAt, updatedAt, dueDate, priority và title. Trang bắt đầu từ 1, tối đa 100 task/trang. Thành công trả `{data}`, riêng danh sách task kèm `meta: {page, limit, total, totalPages}`. Lỗi trả `{error: {code, message, fields?}}`. ID của người khác trả 404. Giới hạn email đăng ký và đăng nhập cộng lại là 15 lượt mỗi 10 phút theo từng địa chỉ.

## Kiểm thử và deploy

```powershell
bun --no-env-file run lint
bun --no-env-file run test

# Nếu máy có Google Chrome, chạy thêm thao tác giao diện bằng Playwright.
$env:TEST_BROWSER = "1"
bun --no-env-file run test
Remove-Item Env:TEST_BROWSER
```

Test tự build Next.js, chạy HTTP trên loopback với MongoDB replica set tạm, kiểm tra dữ liệu nhiều tài khoản và đọc request từ collection. Lần đầu tải MongoDB 7.0.24. Google được mô phỏng bằng khóa RSA tạm và phản hồi OAuth giả, thư viện xác minh thật vẫn chạy. Không gọi Atlas hoặc đăng nhập Google thật.

Trên Vercel chọn Root Directory `server`, framework Next.js và khai báo các biến trên trong Environment Variables. Dùng khóa và tên database riêng cho Preview nếu có. Cho phép kết nối từ môi trường triển khai tới Atlas. Cập nhật APP_URL, callback Google rồi redeploy. Kiểm tra `/api/v1/health` và đặt base URL Flutter release thành origin HTTPS đó cộng `/api/v1`.
