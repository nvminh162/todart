# Roadmap Flutter Speedrun

Bắt đầu với [00 — Manual Setup](lessons/00-manual-setup.md) trên `main`. Tạo nhánh 01 từ `main` rồi tạo từng nhánh còn lại từ nhánh ngay trước đó. Commit trên nhánh hiện tại trước khi chuyển bài.

**MUST LEARN hôm nay** đánh dấu các bài cần tập trung để đọc được source, nối Android đến API, xử lý dữ liệu và thay đổi state. Bài 15 là checkpoint giao diện bắt buộc trong chuỗi. Nếu thời gian ngắn, giữ theme tối giản và tiếp tục bài 16. Mốc thực hành là bài 20, hoặc bài 21 nếu muốn làm trọn một luồng ghi dữ liệu. Bài 22–30 hoàn tất sản phẩm.

| Bài và prompt | Nhánh | Mục tiêu | Ưu tiên |
| --- | --- | --- | --- |
| [01 — Variables and Data Types](lessons/01-dart-variables.md) | `lesson/01-dart-variables` | Khai báo, kiểu và nội suy từ một task | MUST LEARN |
| [02 — Functions](lessons/02-dart-functions.md) | `lesson/02-dart-functions` | Viết hàm xử lý task với tham số và callback | MUST LEARN |
| [03 — Collections](lessons/03-dart-collections.md) | `lesson/03-dart-collections` | Lọc, ánh xạ, sắp xếp và nhóm task | MUST LEARN |
| [04 — Null Safety](lessons/04-dart-null-safety.md) | `lesson/04-dart-null-safety` | Xử lý mô tả, hạn và danh mục nullable | MUST LEARN |
| [05 — Object-Oriented Programming](lessons/05-dart-oop.md) | `lesson/05-dart-oop` | Đọc class, interface, enum và generics trong Dart | MUST LEARN |
| [06 — Asynchronous Programming](lessons/06-dart-async.md) | `lesson/06-dart-async` | Đọc Future, Stream và xử lý lỗi bất đồng bộ | MUST LEARN |
| [07 — Data Models and JSON](lessons/07-dart-models.md) | `lesson/07-dart-models` | Tạo model immutable và hiểu ranh giới JSON | MUST LEARN |
| [08 — Widget Fundamentals](lessons/08-flutter-widget.md) | `lesson/08-flutter-widget` | Đọc widget tree và dựng màn hình đầu tiên | MUST LEARN |
| [09 — Layout](lessons/09-flutter-layout.md) | `lesson/09-flutter-layout` | Sắp xếp task với constraints và Flex | MUST LEARN |
| [10 — Local State](lessons/10-flutter-state.md) | `lesson/10-flutter-state` | Đổi trạng thái task bằng setState | MUST LEARN |
| [11 — Widget Lifecycle](lessons/11-flutter-lifecycle.md) | `lesson/11-flutter-lifecycle` | Quản lý khởi tạo, cập nhật và dọn dẹp tài nguyên | MUST LEARN |
| [12 — Reusable Widgets](lessons/12-flutter-components.md) | `lesson/12-flutter-components` | Tách TaskCard, TaskList và callback | MUST LEARN |
| [13 — Forms and Input](lessons/13-flutter-forms.md) | `lesson/13-flutter-forms` | Tạo task bằng form có validation | MUST LEARN |
| [14 — Navigation](lessons/14-flutter-navigation.md) | `lesson/14-flutter-navigation` | Mở form và chi tiết, chuyển tab với GoRouter | MUST LEARN |
| [15 — Theme and UI](lessons/15-flutter-theme.md) | `lesson/15-flutter-theme` | Dùng Material 3 và theme sáng tối | — |
| [16 — Complete Node.js Backend](lessons/16-nodejs-backend.md) | `lesson/16-nodejs-backend` | Có REST API, SQLite và dữ liệu demo thật | MUST LEARN |
| [17 — Dio and API Client](lessons/17-flutter-dio.md) | `lesson/17-flutter-dio` | Kết nối Android và xử lý lỗi HTTP | MUST LEARN |
| [18 — Fetch Real API](lessons/18-flutter-fetch.md) | `lesson/18-flutter-fetch` | Hiển thị danh sách và chi tiết từ API | MUST LEARN |
| [19 — Async UI States](lessons/19-flutter-async-ui.md) | `lesson/19-flutter-async-ui` | Hiển thị loading, empty, error, retry và refresh | MUST LEARN |
| [20 — Riverpod State Management](lessons/20-flutter-riverpod.md) | `lesson/20-flutter-riverpod` | Chuyển state danh sách sang Riverpod | MUST LEARN |
| [21 — Create Task](lessons/21-flutter-create.md) | `lesson/21-flutter-create` | Gửi POST từ form và cập nhật danh sách | MUST LEARN |
| [22 — Update Task](lessons/22-flutter-update.md) | `lesson/22-flutter-update` | Sửa task và lưu trạng thái bằng PATCH | — |
| [23 — Delete Task](lessons/23-flutter-delete.md) | `lesson/23-flutter-delete` | Xác nhận và xóa task bằng DELETE | — |
| [24 — Search, Filter and Pagination](lessons/24-flutter-query.md) | `lesson/24-flutter-query` | Tìm kiếm, lọc, sắp xếp và tải từng trang | — |
| [25 — Authentication](lessons/25-flutter-auth.md) | `lesson/25-flutter-auth` | Đăng nhập, đăng ký, khôi phục phiên | — |
| [26 — Interceptors and Protected Routes](lessons/26-flutter-interceptor.md) | `lesson/26-flutter-interceptor` | Gắn token, xử lý 401 và bảo vệ route | — |
| [27 — Professional Architecture](lessons/27-flutter-architecture.md) | `lesson/27-flutter-architecture` | Refactor theo feature, repository và MVVM | — |
| [28 — Complete and Polish Application](lessons/28-flutter-polish.md) | `lesson/28-flutter-polish` | Hoàn tất dashboard, category, profile và UX | — |
| [29 — Testing and Debugging](lessons/29-flutter-testing.md) | `lesson/29-flutter-testing` | Dùng DevTools và bổ sung kiểm thử tập trung | — |
| [30 — Final Release](lessons/30-flutter-release.md) | `lesson/30-flutter-release` | Cấu hình HTTPS, ký và tự build APK | — |

## Checkpoint

- **01–07 · 5–10 phút/bài.** Bài Dart chạy trực tiếp bằng `dart run`.
- **08–15 · 10–15 phút/bài.** Todo UI chạy bằng local data trên Android.
- **16–24 · 15–30 phút/bài tích hợp.** API SQLite được hoàn thành ở bài 16. Bài 17–24 dùng JWT demo lấy từ Swagger. Bài 20 đã có danh sách thật và Riverpod.
- **25–30.** App tự quản lý phiên, có đủ tính năng, được kiểm thử và sẵn sàng build APK khi có backend HTTPS mà thiết bị truy cập được. Backend, Auth, Architecture và Release có thể cần thêm thời gian.

Các khoảng thời gian giúp giới hạn khối lượng mỗi bài.
