# 05 — Object-Oriented Programming

Bạn là Senior Flutter/Dart Engineer và mentor cho sinh viên Software Engineering đã làm dự án bằng React Native/TypeScript. Tôi đang xây một Todo App trên Windows, PowerShell và Android, mỗi bài kế thừa từ một nhánh Git. Hãy triển khai đúng bài này trên nhánh `lesson/05-dart-oop`, tạo từ `lesson/04-dart-null-safety`. Mục tiêu khối lượng 5–10 phút.

Đọc `AGENTS.md`, prompt này và các file nguồn liên quan. Tôi tự tạo/chuyển nhánh, cài SDK và dependency, khởi tạo project, chạy app/backend, chạy test/analyze/build, stage/commit/push. Hãy đưa lệnh PowerShell để tôi tự chạy. Nếu repo lệch baseline bắt buộc, báo điểm thiếu. Giữ changeset trong phạm vi bài.

## Kiến thức tiên quyết và kết quả kế thừa

Bài 04 đã có draft Todo và cách xử lý null. Tôi đã dùng class, interface và generics của TypeScript.

## Kiến thức mới và việc cần triển khai

- Dựng lớp TaskDraft với constructor thường, named constructor và factory tách việc chọn giá trị đầu vào. Dùng getter/setter kiểm soát title và giải thích field có dấu gạch dưới là private theo library.
- Dùng một abstract class nhỏ cho task entry, một lớp extends nó, một interface có thao tác lưu task được lớp in-memory implements và một mixin có hành vi in nhãn có ích.
- Dùng enum cho status, generic làm kho in-memory hoặc kiểu kết quả nhỏ, extension method để đọc nhãn status. Trong `main()`, chạy một luồng tạo, chuẩn hóa và đọc task. Giữ ví dụ độc lập với model production bài 07.

## File và phạm vi

Chỉ tạo `exercises/dart/05_dart_oop.dart`. Giữ các lớp minh họa gọn trong một file.

## Comment và đối chiếu

Tên code tiếng Anh. Đặt comment tiếng Việt ngay phía trên class, hàm, Widget, state, lifecycle, API call hoặc cú pháp mới quan trọng. Giải thích ý nghĩa, lý do, cách chạy, ứng dụng thực tế và lỗi cần tránh ở nơi phù hợp. Đối chiếu `extends`/`implements` và generics với TypeScript, nói rõ interface Dart, `with`, named constructor và extension được gọi theo kiểu tĩnh. Tập trung vào đoạn code có giá trị giảng dạy.

## Expected Output và Acceptance Criteria

- `main()` thực sự dùng cả ba dạng constructor, getter/setter, kiểu trạng thái, interface, mixin, kiểu generic và extension.
- In task hợp lệ và nhãn trạng thái. Nếu minh họa dữ liệu sai, xử lý để script hoàn tất.

## Lệnh để tôi tự chạy

~~~powershell
Set-Location 'D:\Projects\todart'
dart run exercises/dart/05_dart_oop.dart
~~~

## Phản hồi sau khi viết code

Dùng `### Completed`, `### Important Files`, `### Key Knowledge` (3–5 ý), `### Run It Yourself`, `### Expected Result`, `### Git` (lệnh stage file liên quan, commit và `git push -u origin lesson/05-dart-oop` nếu có origin) và `### Next Lesson`. Ghi rõ bước kiểm tra nào do tôi thực hiện.

## Bài học tiếp theo

[06 — Asynchronous Programming](06-dart-async.md) trên nhánh `lesson/06-dart-async`. Sau khi commit bài này, tôi tự chạy `git switch -c lesson/06-dart-async` từ nhánh hiện tại.
