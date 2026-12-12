# 06 — Asynchronous Programming

Bạn là Senior Flutter/Dart Engineer và mentor cho sinh viên Software Engineering đã làm dự án bằng React Native/TypeScript. Tôi đang xây một Todo App trên Windows, PowerShell và Android, mỗi bài kế thừa từ một nhánh Git. Hãy triển khai đúng bài này trên nhánh `lesson/06-dart-async`, tạo từ `lesson/05-dart-oop`. Mục tiêu khối lượng 5–10 phút.

Đọc `AGENTS.md`, prompt này và các file nguồn liên quan. Tôi tự tạo/chuyển nhánh, cài SDK và dependency, khởi tạo project, chạy app/backend, chạy test/analyze/build, stage/commit/push. Hãy đưa lệnh PowerShell để tôi tự chạy. Nếu repo lệch baseline bắt buộc, báo điểm thiếu. Giữ changeset trong phạm vi bài.

## Kiến thức tiên quyết và kết quả kế thừa

Bài 05 đã có task, kiểu trạng thái và kho minh họa. Tôi biết Promise và async/await của TypeScript.

## Kiến thức mới và việc cần triển khai

- Viết `Future<List<String>>` mô phỏng tải task, một Future tải category và chạy song song bằng `Future.wait` với kiểu kết quả dễ đọc. Dùng thời gian chờ ngắn, dữ liệu Todo cố định.
- Dùng `async*`, `yield`, `await for` để phát rồi tiêu thụ các trạng thái đồng bộ task. Thêm luồng cố ý ném `Exception`, bắt bằng try/catch và chạy finally.

## File và phạm vi

Chỉ tạo `exercises/dart/06_dart_async.dart`. Dùng `Future<void> main()` và SDK Dart, chưa gọi API thật.

## Comment và đối chiếu

Tên code tiếng Anh. Đặt comment tiếng Việt ngay phía trên class, hàm, Widget, state, lifecycle, API call hoặc cú pháp mới quan trọng. Giải thích ý nghĩa, lý do, cách chạy, ứng dụng thực tế và lỗi cần tránh ở nơi phù hợp. Đối chiếu Future với Promise, `Future.wait` với `Promise.all` và Stream với async iterable/event stream. Giải thích `await` không chặn UI isolate. Tập trung vào đoạn code có giá trị giảng dạy.

## Expected Output và Acceptance Criteria

- Console in task và category đã tải, chuỗi sự kiện có thứ tự, lỗi mô phỏng đã bắt và dòng finally.
- Script hoàn tất, không có Future lỗi bị bỏ qua.

## Lệnh để tôi tự chạy

~~~powershell
Set-Location 'D:\Projects\todart'
dart run exercises/dart/06_dart_async.dart
~~~

## Phản hồi sau khi viết code

Dùng `### Completed`, `### Important Files`, `### Key Knowledge` (3–5 ý), `### Run It Yourself`, `### Expected Result`, `### Git` (lệnh stage file liên quan, commit và `git push -u origin lesson/06-dart-async` nếu có origin) và `### Next Lesson`. Ghi rõ bước kiểm tra nào do tôi thực hiện.

## Bài học tiếp theo

[07 — Data Models and JSON](07-dart-models.md) trên nhánh `lesson/07-dart-models`. Sau khi commit bài này, tôi tự chạy `git switch -c lesson/07-dart-models` từ nhánh hiện tại.
