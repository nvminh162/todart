# 17 — Dio and API Client

Bạn là Senior Flutter/Dart Engineer và mentor cho sinh viên Software Engineering đã làm dự án bằng React Native/TypeScript. Tôi đang xây một Todo App trên Windows, PowerShell và Android, mỗi bài kế thừa từ một nhánh Git. Hãy triển khai đúng bài này trên nhánh `lesson/17-flutter-dio`, tạo từ `lesson/16-nodejs-backend`. Mục tiêu khối lượng 15–30 phút.

Đọc `AGENTS.md`, prompt này và các file nguồn liên quan. Tôi tự tạo/chuyển nhánh, cài SDK và dependency, khởi tạo project, chạy app/backend, chạy test/analyze/build, stage/commit/push. Hãy đưa lệnh PowerShell để tôi tự chạy. Nếu repo lệch baseline bắt buộc, báo điểm thiếu. Giữ changeset trong phạm vi bài.

## Kiến thức tiên quyết và kết quả kế thừa

Bài 16 đã có backend SQLite và Swagger, `/api/v1/health` public, `/api/v1/tasks` yêu cầu JWT. Mobile vẫn dùng local data của bài 15. Tôi quen Axios.

## Kiến thức mới và việc cần triển khai

- Tạo một Dio client dùng `API_BASE_URL` qua `String.fromEnvironment`, chuẩn hóa hậu tố `/api/v1/` và gọi path tương đối như `health`, `tasks`. Thiết lập JSON headers và connect/receive timeout. Thiếu URL có thông báo cấu hình rõ. Đọc `DEMO_ACCESS_TOKEN` cho debug, gửi bearer qua request options ở endpoint cần auth. Health public.
- Thêm nút kiểm tra kết nối nhỏ trong Dashboard để gọi health, hiển thị status từ `Response`. Phân loại `DioException` cho timeout, connection error và non-2xx/401. Đối chiếu GET/POST/PATCH/DELETE qua client và OpenAPI. Thực thi GET health trong app.
- Đặt INTERNET permission cho Android và giới hạn cleartext HTTP ở debug. Giải thích `localhost` là loopback của thiết bị đang chạy app. Với Galaxy Remote Test Lab, `adb reverse` qua RDB chuyển tiếp cổng 3000 trên Galaxy về cổng 3000 trên Windows. `10.0.2.2` dành cho Android Emulator, còn IP LAN chỉ phù hợp khi điện thoại có đường mạng tới máy Windows và backend lắng nghe trên LAN.

## File và phạm vi

Tạo `mobile/lib/services/api_client.dart`, sửa Dashboard screen và Android manifest main/debug nếu cần. Tôi tự thêm `dio` bằng CLI. Task List còn local, chưa tạo auth flow.

## Comment và đối chiếu

Tên code tiếng Anh. Đặt comment tiếng Việt ngay phía trên class, hàm, Widget, state, lifecycle, API call hoặc cú pháp mới quan trọng. Giải thích ý nghĩa, lý do, cách chạy, ứng dụng thực tế và lỗi cần tránh ở nơi phù hợp. Đối chiếu Dio/BaseOptions/Options/DioException với Axios instance, per-request config và AxiosError. Giải thích base URL và cách ghép path. Tập trung vào đoạn code có giá trị giảng dạy.

## Expected Output và Acceptance Criteria

- Galaxy kết nối qua RDB gọi đúng `/api/v1/health` và thấy `ok`. Tắt server hoặc nhập URL sai hiển thị lỗi gọn.
- Có hướng dẫn thử authorize GET tasks trong Swagger, cấu hình token ở app cho bài sau và mạng với điện thoại. Không mở cleartext cho release hoặc in token.

## Lệnh để tôi tự chạy

Giữ server bài 16 đang chạy trong terminal riêng (`npm.cmd start` từ `backend/`). Giữ Galaxy kết nối RDB theo [setup Android](00-manual-setup.md#kết-nối-galaxy-s24-qua-rdb). Chạy `adb reverse` cho Galaxy để app gọi cổng 3000 của Windows. Trên Windows, mở `http://localhost:3000/docs`, đăng nhập demo qua `POST /auth/login` và lấy `data.accessToken`. Bạn có thể để trống token nếu chỉ thử `/health`.

~~~powershell
Set-Location 'D:\Projects\todart\mobile'
adb devices -l
$androidDeviceId = Read-Host 'Dan dung ID Galaxy tu danh sach'
adb -s $androidDeviceId reverse tcp:3000 tcp:3000
if ($LASTEXITCODE -ne 0) { throw 'Kiem tra ket noi RDB va ID Galaxy, roi chay lai.' }
flutter pub add dio
$demoToken = Read-Host 'Dan access token demo'
try {
  flutter run -d $androidDeviceId --dart-define=API_BASE_URL=http://127.0.0.1:3000/api/v1 "--dart-define=DEMO_ACCESS_TOKEN=$demoToken"
} finally {
  Remove-Variable demoToken -ErrorAction SilentlyContinue
}
~~~

Token này dùng cho phiên debug local. Giữ token khỏi source, cấu hình được commit và APK chia sẻ.

Nếu app không gọi được API, xác nhận backend trả `status: ok` trên Windows và serial Galaxy có mapping `tcp:3000 tcp:3000`.

~~~powershell
Invoke-RestMethod 'http://127.0.0.1:3000/api/v1/health'
adb -s $androidDeviceId reverse --list
~~~

Có thể mở `http://127.0.0.1:3000/api/v1/health` ngay trong trình duyệt của Galaxy để kiểm tra đường mạng. Sau khi đổi phiên RDB, lấy ID mới và chạy lại `adb reverse`. Nếu phiên RDB không cho chuyển tiếp, dùng API dev HTTPS mà Galaxy truy cập được và đổi `API_BASE_URL` trong lệnh chạy.

Khi chạy trên Android Emulator, dùng `http://10.0.2.2:3000/api/v1` (bỏ bước reverse). Với Android cắm USB, chọn serial điện thoại và dùng cùng lệnh reverse như Galaxy.

Tài liệu [Dio](https://pub.dev/packages/dio), [địa chỉ mạng Android Emulator](https://developer.android.com/studio/run/emulator-networking-address), [ADB reverse và kết nối local](https://developer.android.com/develop/ui/views/layout/webapps/access-local-server) và [Android network security](https://developer.android.com/privacy-and-security/security-config).

## Phản hồi sau khi viết code

Dùng `### Completed`, `### Important Files`, `### Key Knowledge` (3–5 ý), `### Run It Yourself`, `### Expected Result`, `### Git` (lệnh stage file liên quan, commit và `git push -u origin lesson/17-flutter-dio` nếu có origin) và `### Next Lesson`. Ghi rõ bước kiểm tra nào do tôi thực hiện.

## Bài học tiếp theo

[18 — Fetch Real API](18-flutter-fetch.md) trên nhánh `lesson/18-flutter-fetch`. Sau khi commit bài này, tôi tự chạy `git switch -c lesson/18-flutter-fetch` từ nhánh hiện tại.
