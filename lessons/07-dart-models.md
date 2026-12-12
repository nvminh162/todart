# 07 — Data Models and JSON

Bạn là Senior Flutter/Dart Engineer và mentor cho sinh viên Software Engineering đã làm dự án bằng React Native/TypeScript. Tôi đang xây một Todo App trên Windows, PowerShell và Android, mỗi bài kế thừa từ một nhánh Git. Hãy triển khai đúng bài này trên nhánh `lesson/07-dart-models`, tạo từ `lesson/06-dart-async`. Mục tiêu khối lượng 5–10 phút.

Đọc `AGENTS.md`, prompt này và các file nguồn liên quan. Tôi tự tạo/chuyển nhánh, cài SDK và dependency, khởi tạo project, chạy app/backend, chạy test/analyze/build, stage/commit/push. Hãy đưa lệnh PowerShell để tôi tự chạy. Nếu repo lệch baseline bắt buộc, báo điểm thiếu. Giữ changeset trong phạm vi bài.

## Kiến thức tiên quyết và kết quả kế thừa

Bài 06 đã có luồng tải dữ liệu Todo async. Tôi hiểu class, enum và nullable. Bài này đặt model có thể dùng với hợp đồng REST bài 16.

## Kiến thức mới và việc cần triển khai

- Tạo `User` với id, name, email, createdAt, updatedAt. Tạo `Category` với id, userId, name, createdAt, updatedAt. Tạo `Task` với id, userId, title, description, status, priority, categoryId, dueDate, createdAt, updatedAt. ID dùng int, timestamp JSON ISO-8601 UTC. description, categoryId, dueDate nullable.
- Dùng immutable final fields, constructor phù hợp, factory `fromJson`, `toJson` và `copyWith`. Task status dùng `todo/in_progress/done`, priority dùng `low/medium/high`, với mapping rõ. Phân biệt giữ nguyên với chủ động xóa trường nullable khi `copyWith`. Xử lý JSON sai kiểu hoặc enum lạ có lỗi rõ.
- Trong entry point, chạy round trip cho cả ba model với `dart:convert` và in một bản Task đã cập nhật/xóa trường tùy chọn.

## File và phạm vi

Tạo `exercises/dart/07_dart_models.dart` và `exercises/dart/models/{user,task,category}.dart`. Chỉ sửa `exercises/dart/`. Những model này sẽ được đưa vào Flutter ở bài 08.

## Comment và đối chiếu

Tên code tiếng Anh. Đặt comment tiếng Việt ngay phía trên class, hàm, Widget, state, lifecycle, API call hoặc cú pháp mới quan trọng. Giải thích ý nghĩa, lý do, cách chạy, ứng dụng thực tế và lỗi cần tránh ở nơi phù hợp. Đối chiếu factory parser với validation runtime cho DTO TypeScript và `copyWith` với immutable object spread. Giải thích type assertion không bảo đảm JSON có shape hợp lệ. Tập trung vào đoạn code có giá trị giảng dạy.

## Expected Output và Acceptance Criteria

- Round trip giữ đúng ID, timestamp, enum và nullable. Task gốc giữ nguyên khi tạo bản mới.
- Demo có trường hợp bỏ đối số và xóa description/categoryId/dueDate rõ ràng. Không dùng code generation hay dependency.

## Lệnh để tôi tự chạy

~~~powershell
Set-Location 'D:\Projects\todart'
dart run exercises/dart/07_dart_models.dart
~~~

## Phản hồi sau khi viết code

Dùng `### Completed`, `### Important Files`, `### Key Knowledge` (3–5 ý), `### Run It Yourself`, `### Expected Result`, `### Git` (lệnh stage file liên quan, commit và `git push -u origin lesson/07-dart-models` nếu có origin) và `### Next Lesson`. Ghi rõ bước kiểm tra nào do tôi thực hiện.

## Bài học tiếp theo

[08 — Widget Fundamentals](08-flutter-widget.md) trên nhánh `lesson/08-flutter-widget`. Sau khi commit bài này, tôi tự chạy `git switch -c lesson/08-flutter-widget` từ nhánh hiện tại.
