# 26 — Interceptors and Protected Routes

Bạn là Senior Flutter/Dart Engineer và mentor cho sinh viên Software Engineering đã làm dự án bằng React Native/TypeScript. Tôi đang xây một Todo App trên Windows, PowerShell và Android, mỗi bài kế thừa từ một nhánh Git. Hãy triển khai đúng bài này trên nhánh `lesson/26-flutter-interceptor`, tạo từ `lesson/25-flutter-auth`. Mục tiêu khối lượng có thể cần hơn 30 phút.

Đọc `AGENTS.md`, prompt này và các file nguồn liên quan. Tôi tự tạo/chuyển nhánh, cài SDK và dependency, khởi tạo project, chạy app/backend, chạy test/analyze/build, stage/commit/push. Hãy đưa lệnh PowerShell để tôi tự chạy. Nếu repo lệch baseline bắt buộc, báo điểm thiếu. Giữ changeset trong phạm vi bài.

## Kiến thức tiên quyết và kết quả kế thừa

Bài 25 có login/register, secure storage, bootstrap session và authenticated requests qua request options. GoRouter có Tasks/Dashboard/Profile. Backend dùng access JWT và chưa có refresh endpoint.

## Kiến thức mới và việc cần triển khai

- Thêm Dio interceptor tự gắn `Authorization: Bearer …` từ session hiện tại cho API protected. Giữ public auth và health bỏ qua bearer, hỗ trợ request bootstrap với token đọc từ storage trước khi signed-in. Khi có 401 trên request đã xác thực của phiên hiện tại, xóa phiên/secure storage một lần, phân biệt lỗi login và reply muộn từ phiên cũ. Không retry 401 tự động.
- Dùng `GoRouter.redirect` theo auth state với router ổn định, route loading/auth/protected rõ ràng. Bảo đảm truy cập thẳng vào task detail khi signed out đi đến auth và redirect không loop. Kết nối auth change qua API phù hợp với version go_router, dispose listener theo vòng đời.
- Thêm logout trong profile, dọn dữ liệu task/provider theo phiên để tài khoản khác không thấy dữ liệu cache của tài khoản trước. Luồng timeout mạng giữ auth. Access token hết hạn thì đăng nhập lại.

## File và phạm vi

Sửa `mobile/lib/services/api_client.dart`, auth state, `app_router.dart`, `main.dart`, profile/logout UI và các request call sites đang tự thêm header. Giữ contract backend và các route thao tác Todo.

## Comment và đối chiếu

Tên code tiếng Anh. Đặt comment tiếng Việt ngay phía trên class, hàm, Widget, state, lifecycle, API call hoặc cú pháp mới quan trọng. Giải thích ý nghĩa, lý do, cách chạy, ứng dụng thực tế và lỗi cần tránh ở nơi phù hợp. Đối chiếu interceptor với Axios và GoRouter redirect với auth guard của React Navigation. Giải thích lý do đọc token mỗi request, chống race khi logout rồi đăng nhập lại. Tập trung vào đoạn code có giá trị giảng dạy.

## Expected Output và Acceptance Criteria

- Protected deep link khi chưa đăng nhập về auth. Đăng nhập vào app và logout trở về login. Nút Back không mở lại màn hình protected từ phiên cũ.
- Token hết hạn giữa phiên làm app chuyển về login một lần, nhiều request 401 không gây loop. Login sai còn hiển thị lỗi trên form. Chuyển tài khoản không lộ cache cũ.

## Lệnh để tôi tự chạy

Giữ server bài 16 đang chạy trong terminal riêng (`npm.cmd start` từ `backend/`). Giữ Galaxy kết nối RDB theo [setup Android](00-manual-setup.md#kết-nối-galaxy-s24-qua-rdb). Chạy `adb reverse` cho Galaxy để app gọi cổng 3000 của Windows.

~~~powershell
Set-Location 'D:\Projects\todart\mobile'
adb devices -l
$androidDeviceId = Read-Host 'Dan dung ID Galaxy tu danh sach'
adb -s $androidDeviceId reverse tcp:3000 tcp:3000
if ($LASTEXITCODE -ne 0) { throw 'Kiem tra ket noi RDB va ID Galaxy, roi chay lai.' }
flutter run -d $androidDeviceId --dart-define=API_BASE_URL=http://127.0.0.1:3000/api/v1
~~~

## Phản hồi sau khi viết code

Dùng `### Completed`, `### Important Files`, `### Key Knowledge` (3–5 ý), `### Run It Yourself`, `### Expected Result`, `### Git` (lệnh stage file liên quan, commit và `git push -u origin lesson/26-flutter-interceptor` nếu có origin) và `### Next Lesson`. Ghi rõ bước kiểm tra nào do tôi thực hiện.

## Bài học tiếp theo

[27 — Professional Architecture](27-flutter-architecture.md) trên nhánh `lesson/27-flutter-architecture`. Sau khi commit bài này, tôi tự chạy `git switch -c lesson/27-flutter-architecture` từ nhánh hiện tại.
