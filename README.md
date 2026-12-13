# Todart Mobile

Ứng dụng Flutter cho Android giúp bạn lên kế hoạch tuần, theo dõi từng bước và quản lý công việc trên bảng Kanban. Mobile và [Todart web](https://todart-alpha.vercel.app) dùng chung REST API của Next.js. Khi dùng cùng tài khoản và môi trường, bạn có thể tạo việc trên web rồi kéo làm mới trên Galaxy để xem.

[Lộ trình 30 bài](docs/todo.md) · [Kiểm tra trên Galaxy và ký APK](docs/checklist.md)

## Tính năng

- **Tài khoản** — Đăng ký, đăng nhập bằng email hoặc Google, khôi phục phiên, sửa hồ sơ và đăng xuất.
- **Công việc** — Tạo, sửa, xóa, nhân bản, chia thành các bước, đặt hạn giờ, ưu tiên, danh mục và dấu sao.
- **Lập kế hoạch** — Tìm cả trong checklist, lọc theo trạng thái, xem lịch 7 ngày tới và kéo thả giữa các cột Kanban.
- **Tiến độ** — Xem việc quá hạn, thống kê hoàn thành trong 7 ngày qua và tiến độ từng danh mục. Ứng dụng ghi nhớ giao diện sáng/tối và chế độ danh sách/bảng.

## Cấu hình lần đầu

Repo này chứa ứng dụng Android. Backend Next.js nằm riêng tại `D:\Projects\todart\server`. Các lệnh dưới đây dùng PowerShell trên Windows, Flutter có Dart tương thích với `^3.14.3`, Android SDK và ADB.

```powershell
Set-Location 'D:\Projects\todart\mobile'
flutter pub get
if (-not (Test-Path env/dev.json)) { Copy-Item env/example.json env/dev.json }
if (-not (Test-Path env/prod.json)) { Copy-Item env/example.json env/prod.json }
```

Mở từng file vừa tạo và đặt `API_BASE_URL` theo bảng. File mẫu dùng URL local nên cần đổi URL trong `prod.json` trước khi build.

| Mục đích | File | `API_BASE_URL` |
| --- | --- | --- |
| Chạy local | `env/dev.json` | `http://127.0.0.1:3000/api/v1` |
| Build APK release | `env/prod.json` | `https://todart-alpha.vercel.app/api/v1` |

Để đăng nhập Google, điền `GOOGLE_WEB_CLIENT_ID` bằng Web Client ID khớp với `GOOGLE_CLIENT_ID` của backend tương ứng. Đăng ký OAuth client Android cho `com.fluttermastery.todo_app` với SHA-1 của bản debug và release theo [hướng dẫn cấu hình ký](docs/checklist.md#3-tự-ký-và-build-khi-cần).

Git chỉ theo dõi [file mẫu](env/example.json). Giữ Google Client Secret, khóa JWT và URI MongoDB ở backend. Các giá trị đưa vào ứng dụng có thể được đọc từ APK.

## Chạy local trên Galaxy

**Terminal 1** — Khởi động Next.js nếu server chưa chạy. Giữ cửa sổ này mở.

```powershell
Set-Location 'D:\Projects\todart\server'
bun run dev
```

**Terminal 2** — Mở Samsung Remote Test Lab và kết nối Remote Debug Bridge (RDB). Khi RDB đã nhận Galaxy, bỏ qua `adb connect`.

```powershell
Set-Location 'D:\Projects\todart\mobile'
Invoke-RestMethod 'http://localhost:3000/api/v1/health'
adb devices -l
```

Kiểm tra `data.status` trả về `ok`. Dùng ID ở cột đầu của dòng có trạng thái `device`. Ví dụ dưới đây dùng `localhost:30311`. Khi RDB đổi cổng, chỉ cần sửa dòng đầu.

```powershell
$androidDeviceId = 'localhost:30311'
adb -s $androidDeviceId reverse tcp:3000 tcp:3000
flutter run -d $androidDeviceId --dart-define-from-file=env/dev.json
```

Cổng `30311` chọn Galaxy của phiên RDB. Lệnh `adb reverse` nối cổng `3000` trên Galaxy tới Next.js trên PC. Sau khi kết nối lại RDB, chạy lại cả khối lệnh trên.

| Khi đang phát triển | Thao tác trong terminal Flutter |
| --- | --- |
| Sửa chữ, màu hoặc bố cục | Nhấn `r` để hot reload và giữ state |
| Cần chạy lại `main()` hoặc `initState()` | Nhấn `R` để hot restart |
| Đổi JSON, thêm plugin native hoặc app báo thiếu cả hai biến | Nhấn `q`, sau đó chạy lại lệnh đầy đủ có `--dart-define-from-file=env/dev.json` |

## Đọc mã nguồn

Bắt đầu ở [main.dart](lib/main.dart). Để theo dõi cách một thao tác trên UI đi tới backend, mở lần lượt [TaskEditor](lib/tasks/task_editor.dart) → [TaskController](lib/tasks/task_controller.dart) → [TaskRepository](lib/tasks/task_repository.dart) → [ApiClient](lib/core/api_client.dart).

| Thư mục | Nội dung |
| --- | --- |
| [lib/auth](lib/auth) | Form đăng nhập, Google Sign-In, phiên Riverpod và lưu token bằng Flutter Secure Storage |
| [lib/core](lib/core) | Cấu hình môi trường, HTTP với Dio, giao diện và tùy chọn người dùng |
| [lib/tasks](lib/tasks) | Model, bản nháp, phân trang, tìm kiếm, lịch và Kanban |
| [lib/categories](lib/categories) · [lib/profile](lib/profile) | Quản lý danh mục và hồ sơ |
| [lib/stats](lib/stats) | Tổng quan từ API và biểu đồ theo ngày, danh mục |
| [test](test) | Unit test và widget test với dữ liệu giả |

## Kiểm tra và build APK

Chạy từ thư mục `mobile`. [Test toàn luồng](test/flow_test.dart) mô phỏng đăng nhập, tạo việc, hoàn thành, đăng xuất và đổi tài khoản. Dùng [checklist trên Galaxy](docs/checklist.md) để kiểm tra OAuth thật và đối chiếu với web.

```powershell
flutter analyze
flutter test
```

Sau khi cấu hình khóa ký trong `android/key.properties` và kiểm tra URL production, tạo APK bằng lệnh sau.

```powershell
flutter build apk --release --dart-define-from-file=env/prod.json
```

APK nằm tại `build/app/outputs/flutter-apk/app-release.apk`.
