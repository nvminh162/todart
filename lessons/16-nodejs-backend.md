# 16 — Complete Node.js Backend

Bạn là Senior Flutter/Dart Engineer và mentor cho sinh viên Software Engineering đã làm dự án bằng React Native/TypeScript. Tôi đang xây một Todo App trên Windows, PowerShell và Android, mỗi bài kế thừa từ một nhánh Git. Hãy triển khai đúng bài này trên nhánh `lesson/16-nodejs-backend`, tạo từ `lesson/15-flutter-theme`. Mục tiêu khối lượng có thể cần hơn 30 phút.

Đọc `AGENTS.md`, prompt này và các file nguồn liên quan. Tôi tự tạo/chuyển nhánh, cài SDK và dependency, khởi tạo project, chạy app/backend, chạy test/analyze/build, stage/commit/push. Hãy đưa lệnh PowerShell để tôi tự chạy. Nếu repo lệch baseline bắt buộc, báo điểm thiếu. Giữ changeset trong phạm vi bài.

## Kiến thức tiên quyết và kết quả kế thừa

Bài 15 đã có Flutter Todo local, model User/Task/Category, form và routes. Phase 0 đã tạo `backend/package.json` bằng `npm.cmd init -y`. Tôi biết backend và muốn có toàn bộ API trong bài này. Giữ `mobile/` chạy bằng local data.

## Kiến thức mới và việc cần triển khai

### Stack và triển khai

- Viết toàn bộ backend với JavaScript, Node.js 24 LTS, Express, `node:sqlite`, `jsonwebtoken`, Swagger UI bằng `swagger-ui-express` và password hashing bằng `node:crypto` scrypt với salt ngẫu nhiên, so sánh an toàn khi xác minh. Không lưu mật khẩu plaintext. Dùng SQLite file, FK, indexes cần cho query theo user, prepared statements và transaction khi nhiều cập nhật phải thành công cùng nhau.
- JWT access token có expiry cấu hình, thuật toán ký/xác minh cố định và subject là owner đã xác thực. Dùng validation tại biên và truy vấn theo owner cho list, detail, sửa, xóa, filter category, dashboard và profile. Không nhận userId từ request body để xác định owner. ID người khác trả 404 như ID không tồn tại. Category phải thuộc cùng owner. Xóa category đưa task về chưa phân loại, giữ task và cập nhật timestamp.
- Tạo các script `db:setup`, `db:seed`, `start`. Setup idempotent. Seed có chủ đích, đọc email/mật khẩu demo từ env, tạo category và trên 20 task có status/priority khác nhau, chạy lại không nhân bản hoặc ghi đè thay đổi demo. Secret bắt buộc cấu hình, tài khoản demo chỉ do người học seed cho local. Tách `.env.example` và ignore `.env`, DB SQLite cùng các file journal/WAL, `node_modules/`.
- Swagger UI tại `/docs` với OpenAPI `servers` trỏ `/api/v1`, bearer auth, schemas, ví dụ và toàn bộ status code. Viết backend gọn theo module, không dùng Docker, Redis, microservices, refresh token hoặc migration framework.

### Contract phải giữ cho các bài Flutter

Prefix `/api/v1`. Success `{"data":…}`, riêng list tasks thêm `pagination` ở top level. Error `{"error":{"code":"…","message":"…"}}` với JSON và status tương ứng. Dùng 201 khi tạo resource, 200 cho read/update/login và delete (`{"data":null}`), 400 cho validation, 401 auth, 404 resource/route không có, 409 trùng email/category, 500 cho lỗi nội bộ an toàn.

| Method và path | Auth | Body hoặc kết quả chính |
| --- | --- | --- |
| `POST /auth/register` | Public | `{name,email,password}` → `{accessToken,user}`. Kiểm tra email, chuẩn hóa case và độ dài mật khẩu |
| `POST /auth/login` | Public | `{email,password}` → `{accessToken,user}` |
| `GET /users/me` | Bearer | Trả User hiện tại |
| `PATCH /users/me` | Bearer | `{name}` → User đã đổi tên. Email chỉ đọc ở profile |
| `GET /tasks` | Bearer | Trả mảng Task và `pagination` |
| `GET /tasks/:id` | Bearer | Trả một Task của owner |
| `POST /tasks` | Bearer | `{title,description?,status?,priority?,categoryId?,dueDate?}` → Task tạo mới |
| `PATCH /tasks/:id` | Bearer | Sửa các field cho phép từ POST, giữ giá trị cũ khi field vắng mặt và trả Task |
| `PATCH /tasks/:id/status` | Bearer | `{status}` → Task đã cập nhật trạng thái |
| `DELETE /tasks/:id` | Bearer | Xóa một Task |
| `GET /categories` | Bearer | Trả mảng Category của owner |
| `POST /categories` | Bearer | `{name}` → Category mới |
| `PATCH /categories/:id` | Bearer | `{name}` → Category đã sửa |
| `DELETE /categories/:id` | Bearer | Xóa Category, giữ các Task |
| `GET /dashboard/summary` | Bearer | `{total,todo,inProgress,done}` đếm theo owner |
| `GET /health` | Public | `{status:"ok"}` |

- IDs là số nguyên dương. User gồm `id,name,email,createdAt,updatedAt`. Category gồm `id,userId,name,createdAt,updatedAt`. Task gồm `id,userId,title,description,status,priority,categoryId,dueDate,createdAt,updatedAt`. Ngày giờ xuất ISO-8601 UTC, `description,categoryId,dueDate` nullable, GET phải trả các field này cả khi null. POST mặc định `todo` và `medium`. PATCH gửi null để xóa giá trị nullable. Title trim, giới hạn 120 ký tự. Từ chối body thiếu field bắt buộc, field không cho sửa hoặc enum/date sai.
- `status` là `todo|in_progress|done` và `priority` là `low|medium|high`. `GET /tasks` nhận `search,status,priority,categoryId,sortBy,sortOrder,page,limit`. Search chuỗi literal trong title/description, filter kết hợp, `categoryId` là ID số. Sort allowlist `createdAt,updatedAt,dueDate,title,priority`. Sắp xếp priority theo thứ tự nghiệp vụ và tie-break ổn định theo id. Mặc định `createdAt desc`, `page=1`, `limit=20`, giới hạn limit 100. `pagination` gồm `{page,limit,total,totalPages}` sau khi filter, list rỗng khi hết trang. Ghi rõ các điều kiện này trong OpenAPI.
- Serve local mặc định `127.0.0.1:3000`. Cho đổi `HOST` và `PORT` qua env. Bài 17–24 lấy access token demo tại Swagger, bài 25 trở đi dùng auth trong app. Để bài 30 có thể trỏ vào server thật, app backend phải chạy bằng biến môi trường và lưu trên volume/thư mục có persistence.

## File và phạm vi

Sửa `backend/package.json` với scripts và dependencies tương thích Node 24. Tạo `backend/src/` cho server, DB/schema, auth, routes và middleware ở mức cần thiết, thêm `backend/openapi.json`, `backend/.env.example`, `backend/.gitignore`. Nêu các biến `HOST`, `PORT`, `DB_PATH`, `JWT_SECRET`, `JWT_EXPIRES_IN`, `DEMO_EMAIL`, `DEMO_PASSWORD`. Tôi tự cài dependencies và commit lockfile do npm tạo.

## Comment và đối chiếu

Tên code tiếng Anh. Đặt comment tiếng Việt ngay phía trên class, hàm, Widget, state, lifecycle, API call hoặc cú pháp mới quan trọng. Giải thích ý nghĩa, lý do, cách chạy, ứng dụng thực tế và lỗi cần tránh ở nơi phù hợp. Vì tôi biết backend, chỉ dùng comment ngắn ở JWT middleware, trust boundary và SQLite. Liên hệ handler và JSON runtime validation với Express/TypeScript tôi đã biết, rồi chỉ rõ các field Flutter dùng để map DTO. Tập trung vào đoạn code có giá trị giảng dạy.

## Expected Output và Acceptance Criteria

- Swagger hiển thị đủ 16 endpoint (bao gồm health) và hỗ trợ nhập Bearer JWT. App Flutter hiện tại không cần thay đổi.
- Health trả 200. Login demo và gọi list thấy dữ liệu seed. Search/filter/sort/page cho kết quả đúng. Tạo task, sửa trạng thái, khởi động lại server, đọc lại thấy task còn rồi xóa thành công.
- Kiểm tra bằng hai tài khoản: list tách biệt, token thiếu/hết hạn trả 401, tài khoản hai không thể đọc/sửa/xóa task hoặc gắn category của tài khoản một. Xóa category vẫn đọc được task với `categoryId:null`.
- Backend trả JSON lỗi nhất quán cho request sai và không lộ hash, token, secret hay stack trace. Setup và seed chạy lại an toàn.

## Lệnh để tôi tự chạy

Tại `backend/`, tôi tự chạy các bước dưới đây. Nếu `.env` đã có, giữ cấu hình hiện tại. Đặt `JWT_SECRET` bằng chuỗi ngẫu nhiên sinh bởi lệnh bên dưới, nhập `DEMO_EMAIL` và `DEMO_PASSWORD` của riêng tôi vào file local. Giữ `HOST=127.0.0.1` cho Galaxy qua Samsung RDB (bài 17 chuyển tiếp cổng bằng `adb reverse`), `PORT=3000` và `DB_PATH` trỏ file SQLite. `JWT_EXPIRES_IN` có thể là `2h` cho bài học local.

~~~powershell
Set-Location 'D:\Projects\todart\backend'
npm.cmd install
if (-not (Test-Path .env)) { Copy-Item .env.example .env }
node -p "require('node:crypto').randomBytes(32).toString('hex')"
notepad .env
~~~

Sau khi lưu `.env`:

~~~powershell
npm.cmd run db:setup
npm.cmd run db:seed
npm.cmd start
~~~

Mở PowerShell khác để kiểm tra rồi mở Swagger.

~~~powershell
Invoke-RestMethod 'http://127.0.0.1:3000/api/v1/health'
Start-Process 'http://localhost:3000/docs'
~~~

Trong Swagger, dùng `POST /auth/login` rồi sao chép `data.accessToken` vào **Authorize**. Thử `GET /tasks` với `page=2`, `limit=5`, rồi tạo và cập nhật task. Dùng `POST /auth/register` để có tài khoản kiểm tra isolation. Để kiểm tra persistence, dừng server bằng Ctrl+C, chạy lại `npm.cmd start`, đăng nhập và đọc task vừa tạo. Tài liệu [SQLite tích hợp trong Node.js](https://nodejs.org/api/sqlite.html).

## Phản hồi sau khi viết code

Dùng `### Completed`, `### Important Files`, `### Key Knowledge` (3–5 ý), `### Run It Yourself`, `### Expected Result`, `### Git` (lệnh stage file liên quan, commit và `git push -u origin lesson/16-nodejs-backend` nếu có origin) và `### Next Lesson`. Ghi rõ bước kiểm tra nào do tôi thực hiện.

## Bài học tiếp theo

[17 — Dio and API Client](17-flutter-dio.md) trên nhánh `lesson/17-flutter-dio`. Sau khi commit bài này, tôi tự chạy `git switch -c lesson/17-flutter-dio` từ nhánh hiện tại.
