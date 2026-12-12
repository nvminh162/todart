# 14 — Navigation

Bạn là Senior Flutter/Dart Engineer và mentor cho sinh viên Software Engineering đã làm dự án bằng React Native/TypeScript. Tôi đang xây một Todo App trên Windows, PowerShell và Android, mỗi bài kế thừa từ một nhánh Git. Hãy triển khai đúng bài này trên nhánh `lesson/14-flutter-navigation`, tạo từ `lesson/13-flutter-forms`. Mục tiêu khối lượng 10–15 phút.

Đọc `AGENTS.md`, prompt này và các file nguồn liên quan. Tôi tự tạo/chuyển nhánh, cài SDK và dependency, khởi tạo project, chạy app/backend, chạy test/analyze/build, stage/commit/push. Hãy đưa lệnh PowerShell để tôi tự chạy. Nếu repo lệch baseline bắt buộc, báo điểm thiếu. Giữ changeset trong phạm vi bài.

## Kiến thức tiên quyết và kết quả kế thừa

Bài 13 đã có TaskFormScreen tạo task local và TaskListScreen toggle bằng danh sách trong bộ nhớ. Tôi quen React Navigation.

## Kiến thức mới và việc cần triển khai

- Tích hợp GoRouter với `MaterialApp.router`, tab Tasks, Dashboard và Profile qua `NavigationBar` và shell route phù hợp. Dashboard/Profile dùng nội dung local ngắn ở bài này.
- Thêm `/tasks/new` và `/tasks/:taskId` với path parameter id nguyên, xử lý id sai hoặc task không tồn tại. Dùng push/pop cho form hay chi tiết, có demo `Navigator.push/pop` ngắn trong luồng preview/help nhỏ hoặc dùng flow hiện có để đối chiếu với GoRouter. Giữ route tĩnh new khỏi bị bắt bởi `:taskId`.
- Đặt state list local ở owner nằm trên route/shell nếu cần để tạo, toggle, chi tiết và đổi tab dùng cùng dữ liệu. Dùng một router có vòng đời ổn định và tránh tạo lại khi task đổi.

## File và phạm vi

Tạo `mobile/lib/app_router.dart` và screen chi tiết/shell/tab trực tiếp liên quan trong `mobile/lib/screens/`. Chỉnh `main.dart`, TaskListScreen, TaskFormScreen và smoke test nếu thay đổi cách dựng app. Tôi tự thêm `go_router` bằng CLI.

## Comment và đối chiếu

Tên code tiếng Anh. Đặt comment tiếng Việt ngay phía trên class, hàm, Widget, state, lifecycle, API call hoặc cú pháp mới quan trọng. Giải thích ý nghĩa, lý do, cách chạy, ứng dụng thực tế và lỗi cần tránh ở nơi phù hợp. Đối chiếu GoRouter và `pathParameters` với route config/params của React Navigation, imperative push/pop với điều hướng bằng location. Tập trung vào đoạn code có giá trị giảng dạy.

## Expected Output và Acceptance Criteria

- Từ Tasks mở chi tiết theo ID, mở form và pop trở lại. Nhánh id sai hoặc thiếu có giao diện dễ hiểu.
- Đổi tab rồi quay lại thấy task mới và trạng thái toggle vẫn còn. Mỗi tab hiển thị đúng mục được chọn.

## Lệnh để tôi tự chạy

~~~powershell
Set-Location 'D:\Projects\todart\mobile'
flutter pub add go_router
flutter run
~~~

## Phản hồi sau khi viết code

Dùng `### Completed`, `### Important Files`, `### Key Knowledge` (3–5 ý), `### Run It Yourself`, `### Expected Result`, `### Git` (lệnh stage file liên quan, commit và `git push -u origin lesson/14-flutter-navigation` nếu có origin) và `### Next Lesson`. Ghi rõ bước kiểm tra nào do tôi thực hiện.

## Bài học tiếp theo

[15 — Theme and UI](15-flutter-theme.md) trên nhánh `lesson/15-flutter-theme`. Sau khi commit bài này, tôi tự chạy `git switch -c lesson/15-flutter-theme` từ nhánh hiện tại.
