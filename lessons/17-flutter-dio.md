# 17 — Dio and API Client

Bạn là Senior Flutter/Dart Engineer và mentor cho sinh viên Software Engineering đã làm dự án bằng React Native/TypeScript. Tôi đang xây một Todo App trên Windows, PowerShell và Android, mỗi bài kế thừa từ một nhánh Git. Hãy triển khai đúng bài này trên nhánh `lesson/17-flutter-dio`, tạo từ `lesson/16-nodejs-backend`. Mục tiêu khối lượng 15–30 phút.

Đọc `AGENTS.md`, prompt này và các file nguồn liên quan. Tôi tự tạo/chuyển nhánh, cài SDK và dependency, khởi tạo project, chạy app/backend, chạy test/analyze/build, stage/commit/push. Hãy đưa lệnh PowerShell để tôi tự chạy. Nếu repo lệch baseline bắt buộc, báo điểm thiếu. Giữ changeset trong phạm vi bài.

## Kiến thức tiên quyết và kết quả kế thừa

Bài 16 đã có backend SQLite và Swagger, `/api/v1/health` public, `/api/v1/tasks` yêu cầu JWT. Mobile vẫn dùng local data của bài 15. Tôi quen Axios.

## Kiến thức mới và việc cần triển khai

- Tạo một Dio client dùng `API_BASE_URL` qua `String.fromEnvironment`, chuẩn hóa hậu tố `/api/v1/` và gọi path tương đối như `health`, `tasks`. Thiết lập JSON headers và connect/receive timeout. Thiếu URL có thông báo cấu hình rõ. Đọc `DEMO_ACCESS_TOKEN` cho debug, gửi bearer qua request options ở endpoint cần auth. Health public.
- Thêm nút kiểm tra kết nối nhỏ trong Dashboard để gọi health, hiển thị status từ `Response`. Phân loại `DioException` cho timeout, connection error và non-2xx/401. Đối chiếu GET/POST/PATCH/DELETE qua client và OpenAPI. Thực thi GET health trong app.
- Đặt INTERNET permission cho Android và cleartext HTTP chỉ ở debug manifest. Giải thích `localhost` là nơi app đang chạy, `10.0.2.2` là loopback máy Windows từ Android Emulator, điện thoại thật dùng LAN IP hoặc `adb reverse` qua USB. Với LAN, đổi HOST backend, cùng Wi-Fi và cho phép cổng từ mạng private.

## File và phạm vi

Tạo `mobile/lib/services/api_client.dart`, sửa Dashboard screen và Android manifest main/debug nếu cần. Tôi tự thêm `dio` bằng CLI. Task List còn local, chưa tạo auth flow.

## Comment và đối chiếu

Tên code tiếng Anh. Đặt comment tiếng Việt ngay phía trên class, hàm, Widget, state, lifecycle, API call hoặc cú pháp mới quan trọng. Giải thích ý nghĩa, lý do, cách chạy, ứng dụng thực tế và lỗi cần tránh ở nơi phù hợp. Đối chiếu Dio/BaseOptions/Options/DioException với Axios instance, per-request config và AxiosError. Giải thích base URL và cách ghép path. Tập trung vào đoạn code có giá trị giảng dạy.

## Expected Output và Acceptance Criteria

- Android Emulator gọi đúng `/api/v1/health` và thấy `ok`. Tắt server hoặc nhập URL sai hiển thị lỗi gọn.
- Có hướng dẫn thử authorize GET tasks trong Swagger, cấu hình token ở app cho bài sau và mạng với điện thoại. Không mở cleartext cho release hoặc in token.

## Lệnh để tôi tự chạy

Giữ server bài 16 đang chạy trong terminal riêng (`npm.cmd start` từ `backend/`). Trên máy Windows mở `http://localhost:3000/docs`, gọi `POST /auth/login` bằng tài khoản demo rồi lấy `data.accessToken`. Khối sau dùng Android Emulator. Khi dùng điện thoại, có thể chạy `adb reverse tcp:3000 tcp:3000` và thay origin thành `http://127.0.0.1:3000`, hoặc dùng IP LAN của Windows nếu server lắng nghe trên LAN. Giữ hậu tố `/api/v1`.

~~~powershell
Set-Location 'D:\Projects\todart\mobile'
flutter pub add dio
$demoToken = Read-Host 'Dan access token demo'
try {
  flutter run --dart-define=API_BASE_URL=http://10.0.2.2:3000/api/v1 "--dart-define=DEMO_ACCESS_TOKEN=$demoToken"
} finally {
  Remove-Variable demoToken -ErrorAction SilentlyContinue
}
~~~

Token này dùng cho phiên debug local. Giữ token khỏi source, cấu hình được commit và APK chia sẻ.

Kiểm tra kết nối host và IP LAN khi cần.

~~~powershell
Invoke-RestMethod 'http://127.0.0.1:3000/api/v1/health'
adb reverse tcp:3000 tcp:3000
ipconfig
~~~

Tài liệu [Dio](https://pub.dev/packages/dio), [địa chỉ mạng Android Emulator](https://developer.android.com/studio/run/emulator-networking-address), [ADB reverse và kết nối local](https://developer.android.com/develop/ui/views/layout/webapps/access-local-server) và [Android network security](https://developer.android.com/privacy-and-security/security-config).

## Phản hồi sau khi viết code

Dùng `### Completed`, `### Important Files`, `### Key Knowledge` (3–5 ý), `### Run It Yourself`, `### Expected Result`, `### Git` (lệnh stage file liên quan, commit và `git push -u origin lesson/17-flutter-dio` nếu có origin) và `### Next Lesson`. Ghi rõ bước kiểm tra nào do tôi thực hiện.

## Bài học tiếp theo

[18 — Fetch Real API](18-flutter-fetch.md) trên nhánh `lesson/18-flutter-fetch`. Sau khi commit bài này, tôi tự chạy `git switch -c lesson/18-flutter-fetch` từ nhánh hiện tại.
