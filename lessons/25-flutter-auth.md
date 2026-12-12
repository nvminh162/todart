# 25 — Authentication

Bạn là Senior Flutter/Dart Engineer và mentor cho sinh viên Software Engineering đã làm dự án bằng React Native/TypeScript. Tôi đang xây một Todo App trên Windows, PowerShell và Android, mỗi bài kế thừa từ một nhánh Git. Hãy triển khai đúng bài này trên nhánh `lesson/25-flutter-auth`, tạo từ `lesson/24-flutter-query`. Mục tiêu khối lượng có thể cần hơn 30 phút.

Đọc `AGENTS.md`, prompt này và các file nguồn liên quan. Tôi tự tạo/chuyển nhánh, cài SDK và dependency, khởi tạo project, chạy app/backend, chạy test/analyze/build, stage/commit/push. Hãy đưa lệnh PowerShell để tôi tự chạy. Nếu repo lệch baseline bắt buộc, báo điểm thiếu. Giữ changeset trong phạm vi bài.

## Kiến thức tiên quyết và kết quả kế thừa

Bài 24 đã có CRUD, filtering/pagination với Dio/Riverpod và JWT demo truyền từ CLI. Backend có register/login và GET `/users/me`. OpenAPI trả `{data:{accessToken,user}}` ở auth.

## Kiến thức mới và việc cần triển khai

- Tạo AuthApi và Riverpod auth state lưu session có user và access token. Tạo login/register form có validation và loading. App lúc khởi tạo có loading và xử lý lỗi rõ, hiện login/register khi chưa đăng nhập, hiện màn hình Todo sau khi có session.
- Dùng `flutter_secure_storage` lưu access token, không lưu password. Khi app mở lại, hydrate token và gọi `GET /users/me` để lấy User và kiểm tra phiên. 401 ở bootstrap xóa token, lỗi mạng hiện Retry và giữ phiên. Đọc hướng dẫn SDK/Android backup theo phiên bản package thực tế và chỉnh Android nếu cần.
- Bỏ cấu hình/lệnh `DEMO_ACCESS_TOKEN` khỏi phần app. Ở bài này dùng request options đọc access token hiện tại cho request protected hoặc truyền token bootstrap rõ ràng. Giữ request login/register public. Interceptor tập trung, redirect và logout sẽ ở bài 26.

## File và phạm vi

Thêm `mobile/lib/services/auth_api.dart`, `mobile/lib/state/auth_providers.dart`, login/register screens và secure storage tối giản. Chỉnh setup app và các call site dùng token. Cập nhật smoke test có sẵn để thay auth/secure storage bằng fake nếu điểm vào ứng dụng đổi. Tôi tự thêm `flutter_secure_storage` bằng CLI.

## Comment và đối chiếu

Tên code tiếng Anh. Đặt comment tiếng Việt ngay phía trên class, hàm, Widget, state, lifecycle, API call hoặc cú pháp mới quan trọng. Giải thích ý nghĩa, lý do, cách chạy, ứng dụng thực tế và lỗi cần tránh ở nơi phù hợp. Đối chiếu secure storage với Keychain/Keystore adapter của RN và bootstrap session với async auth hydration. JWT access token có hạn, server kiểm tra chữ ký. Tập trung vào đoạn code có giá trị giảng dạy.

## Expected Output và Acceptance Criteria

- Đăng ký và đăng nhập đều vào app. Login sai hiện lỗi form. Giữ token khỏi log và source.
- Đóng/mở lại app khôi phục phiên còn hạn. Token hết hạn lúc bootstrap đưa người dùng về login. Backend offline không tự xóa token.

## Lệnh để tôi tự chạy

Giữ server bài 16 đang chạy trong terminal riêng (`npm.cmd start` từ `backend/`). Giữ Galaxy kết nối RDB theo [setup Android](00-manual-setup.md#kết-nối-galaxy-s24-qua-rdb). Chạy `adb reverse` cho Galaxy để app gọi cổng 3000 của Windows.

~~~powershell
Set-Location 'D:\Projects\todart\mobile'
adb devices -l
$androidDeviceId = Read-Host 'Dan dung ID Galaxy tu danh sach'
adb -s $androidDeviceId reverse tcp:3000 tcp:3000
if ($LASTEXITCODE -ne 0) { throw 'Kiem tra ket noi RDB va ID Galaxy, roi chay lai.' }
flutter pub add flutter_secure_storage
flutter run -d $androidDeviceId --dart-define=API_BASE_URL=http://127.0.0.1:3000/api/v1
~~~

Tài liệu [flutter_secure_storage và thiết lập Android](https://pub.dev/packages/flutter_secure_storage).

## Phản hồi sau khi viết code

Dùng `### Completed`, `### Important Files`, `### Key Knowledge` (3–5 ý), `### Run It Yourself`, `### Expected Result`, `### Git` (lệnh stage file liên quan, commit và `git push -u origin lesson/25-flutter-auth` nếu có origin) và `### Next Lesson`. Ghi rõ bước kiểm tra nào do tôi thực hiện.

## Bài học tiếp theo

[26 — Interceptors and Protected Routes](26-flutter-interceptor.md) trên nhánh `lesson/26-flutter-interceptor`. Sau khi commit bài này, tôi tự chạy `git switch -c lesson/26-flutter-interceptor` từ nhánh hiện tại.
