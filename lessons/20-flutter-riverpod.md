# 20 — Riverpod State Management

Bạn là Senior Flutter/Dart Engineer và mentor cho sinh viên Software Engineering đã làm dự án bằng React Native/TypeScript. Tôi đang xây một Todo App trên Windows, PowerShell và Android, mỗi bài kế thừa từ một nhánh Git. Hãy triển khai đúng bài này trên nhánh `lesson/20-flutter-riverpod`, tạo từ `lesson/19-flutter-async-ui`. Mục tiêu khối lượng 15–30 phút.

Đọc `AGENTS.md`, prompt này và các file nguồn liên quan. Tôi tự tạo/chuyển nhánh, cài SDK và dependency, khởi tạo project, chạy app/backend, chạy test/analyze/build, stage/commit/push. Hãy đưa lệnh PowerShell để tôi tự chạy. Nếu repo lệch baseline bắt buộc, báo điểm thiếu. Giữ changeset trong phạm vi bài.

## Kiến thức tiên quyết và kết quả kế thừa

Bài 19 đã có loading, data, empty, error, retry, pull-to-refresh bằng FutureBuilder. Dio/TaskApi dùng backend và JWT demo. Tôi từng dùng Redux, Zustand và TanStack Query.

## Kiến thức mới và việc cần triển khai

- Bọc app bằng `ProviderScope`. Đăng ký Dio/TaskApi bằng `Provider`, đóng Dio khi provider dispose nếu provider là owner. Dùng `AsyncNotifier<List<Task>>` và `AsyncValue` để làm nguồn state chính của list. Thêm `Notifier` đồng bộ cho tùy chọn chỉ hiển thị task chưa hoàn tất trên trang hiện tại. Giữ chú thích đây là filter local, bài 24 sẽ thay bằng query server.
- Dùng `ConsumerWidget` cho phần đơn giản và `ConsumerStatefulWidget` ở chỗ sở hữu ScrollController nếu cần. Minh họa `ref.watch` đọc reactive state, `ref.read` trong event handler, và một `ref.listen` cho side effect như thông báo lỗi refresh. Giữ retry và pull-to-refresh qua invalidation/refresh, tránh vừa gọi thủ công vừa watch tạo request kép.
- Dùng khai báo provider Dart trực tiếp theo version của `flutter_riverpod`, chưa cần generator. Điều chỉnh smoke test hiện có để có ProviderScope/override cho API nếu cần.

## File và phạm vi

Tạo `mobile/lib/state/task_providers.dart` và sửa `main.dart`, TaskListScreen cùng các call sites cần dùng cùng Api instance. Tôi tự thêm `flutter_riverpod` bằng CLI.

## Comment và đối chiếu

Tên code tiếng Anh. Đặt comment tiếng Việt ngay phía trên class, hàm, Widget, state, lifecycle, API call hoặc cú pháp mới quan trọng. Giải thích ý nghĩa, lý do, cách chạy, ứng dụng thực tế và lỗi cần tránh ở nơi phù hợp. Đối chiếu Notifier với slice/store Redux/Zustand, AsyncNotifier/AsyncValue với TanStack Query và `ref.watch/read/listen` với subscription, event handler và side effect. Tập trung vào đoạn code có giá trị giảng dạy.

## Expected Output và Acceptance Criteria

- List giữ loading/empty/error/retry/refresh trên Riverpod, không còn FutureBuilder làm nguồn list song song.
- Toggle tùy chọn local đổi phần hiển thị mà chưa refetch. Refresh làm một lượt tải và model vẫn lấy từ API.

## Lệnh để tôi tự chạy

Giữ server bài 16 đang chạy trong terminal riêng (`npm.cmd start` từ `backend/`). Giữ Galaxy kết nối RDB theo [setup Android](00-manual-setup.md#kết-nối-galaxy-s24-qua-rdb). Chạy `adb reverse` cho Galaxy để app gọi cổng 3000 của Windows. Trên Windows, mở `http://localhost:3000/docs`, đăng nhập demo qua `POST /auth/login` và lấy `data.accessToken`.

~~~powershell
Set-Location 'D:\Projects\todart\mobile'
adb devices -l
$androidDeviceId = Read-Host 'Dan dung ID Galaxy tu danh sach'
adb -s $androidDeviceId reverse tcp:3000 tcp:3000
if ($LASTEXITCODE -ne 0) { throw 'Kiem tra ket noi RDB va ID Galaxy, roi chay lai.' }
flutter pub add flutter_riverpod
$demoToken = Read-Host 'Dan access token demo'
try {
  flutter run -d $androidDeviceId --dart-define=API_BASE_URL=http://127.0.0.1:3000/api/v1 "--dart-define=DEMO_ACCESS_TOKEN=$demoToken"
} finally {
  Remove-Variable demoToken -ErrorAction SilentlyContinue
}
~~~

Token này dùng cho phiên debug local. Giữ token khỏi source, cấu hình được commit và APK chia sẻ.

Tài liệu [Riverpod Providers](https://riverpod.dev/docs/concepts2/providers).

## Phản hồi sau khi viết code

Dùng `### Completed`, `### Important Files`, `### Key Knowledge` (3–5 ý), `### Run It Yourself`, `### Expected Result`, `### Git` (lệnh stage file liên quan, commit và `git push -u origin lesson/20-flutter-riverpod` nếu có origin) và `### Next Lesson`. Ghi rõ bước kiểm tra nào do tôi thực hiện.

## Bài học tiếp theo

[21 — Create Task](21-flutter-create.md) trên nhánh `lesson/21-flutter-create`. Sau khi commit bài này, tôi tự chạy `git switch -c lesson/21-flutter-create` từ nhánh hiện tại.
