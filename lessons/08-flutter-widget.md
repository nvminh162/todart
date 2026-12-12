# 08 — Widget Fundamentals

Bạn là Senior Flutter/Dart Engineer và mentor cho sinh viên Software Engineering đã làm dự án bằng React Native/TypeScript. Tôi đang xây một Todo App trên Windows, PowerShell và Android, mỗi bài kế thừa từ một nhánh Git. Hãy triển khai đúng bài này trên nhánh `lesson/08-flutter-widget`, tạo từ `lesson/07-dart-models`. Mục tiêu khối lượng 10–15 phút.

Đọc `AGENTS.md`, prompt này và các file nguồn liên quan. Tôi tự tạo/chuyển nhánh, cài SDK và dependency, khởi tạo project, chạy app/backend, chạy test/analyze/build, stage/commit/push. Hãy đưa lệnh PowerShell để tôi tự chạy. Nếu repo lệch baseline bắt buộc, báo điểm thiếu. Giữ changeset trong phạm vi bài.

## Kiến thức tiên quyết và kết quả kế thừa

Manual Setup đã tạo Flutter counter app trong `mobile/`. Bài 07 có model Dart immutable và các bài Dart vẫn chạy riêng. Tôi biết JSX và React Component.

## Kiến thức mới và việc cần triển khai

- Thay counter bằng `TodoApp` và `TaskListScreen`: `runApp`, widget tree, `MaterialApp`, `Scaffold`, `AppBar`, `Text`, `Container`, `BuildContext` và `build`.
- Đưa User, Task, Category và enum từ bài 07 vào package Flutter, giữ chung contract JSON. Tạo local fixtures nhỏ và hiển thị một task mẫu. Cập nhật smoke test counter được Flutter tạo để tìm app shell hoặc tiêu đề `Todo`.

## File và phạm vi

Tạo `mobile/lib/models/`, `mobile/lib/data/demo_tasks.dart` và `mobile/lib/screens/task_list_screen.dart`. Sửa `mobile/lib/main.dart` và `mobile/test/widget_test.dart`. Dùng import từ Flutter package cho model đã chuyển, giữ bài Dart có thể chạy riêng.

## Comment và đối chiếu

Tên code tiếng Anh. Đặt comment tiếng Việt ngay phía trên class, hàm, Widget, state, lifecycle, API call hoặc cú pháp mới quan trọng. Giải thích ý nghĩa, lý do, cách chạy, ứng dụng thực tế và lỗi cần tránh ở nơi phù hợp. Đối chiếu Widget với React Component, `build` với render và giải thích `BuildContext` là vị trí trong cây, từ đó tìm các ancestor như `Theme`. Tập trung vào đoạn code có giá trị giảng dạy.

## Expected Output và Acceptance Criteria

- Android hiển thị AppBar Todo và tên task mẫu thay cho counter.
- App có model và fixtures, UI đọc được fixture. Smoke test hiện có phản ánh màn hình mới.

## Lệnh để tôi tự chạy

~~~powershell
Set-Location 'D:\Projects\todart\mobile'
flutter run
~~~

## Phản hồi sau khi viết code

Dùng `### Completed`, `### Important Files`, `### Key Knowledge` (3–5 ý), `### Run It Yourself`, `### Expected Result`, `### Git` (lệnh stage file liên quan, commit và `git push -u origin lesson/08-flutter-widget` nếu có origin) và `### Next Lesson`. Ghi rõ bước kiểm tra nào do tôi thực hiện.

## Bài học tiếp theo

[09 — Layout](09-flutter-layout.md) trên nhánh `lesson/09-flutter-layout`. Sau khi commit bài này, tôi tự chạy `git switch -c lesson/09-flutter-layout` từ nhánh hiện tại.
