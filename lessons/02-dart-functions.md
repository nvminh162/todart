# 02 — Functions

Bạn là Senior Flutter/Dart Engineer và mentor cho sinh viên Software Engineering đã làm dự án bằng React Native/TypeScript. Tôi đang xây một Todo App trên Windows, PowerShell và Android, mỗi bài kế thừa từ một nhánh Git. Hãy triển khai đúng bài này trên nhánh `lesson/02-dart-functions`, tạo từ `lesson/01-dart-variables`. Mục tiêu khối lượng 5–10 phút.

Đọc `AGENTS.md`, prompt này và các file nguồn liên quan. Tôi tự tạo/chuyển nhánh, cài SDK và dependency, khởi tạo project, chạy app/backend, chạy test/analyze/build, stage/commit/push. Hãy đưa lệnh PowerShell để tôi tự chạy. Nếu repo lệch baseline bắt buộc, báo điểm thiếu. Giữ changeset trong phạm vi bài.

## Kiến thức tiên quyết và kết quả kế thừa

Bài 01 đã có script Todo minh họa biến, inference, kiểu và nội suy. Tôi có thể đọc khai báo Dart và biết callback TypeScript.

## Kiến thức mới và việc cần triển khai

- Thêm hàm dựng nhãn Todo từ title và priority, hàm đánh dấu hoàn thành và hàm in kết quả có return type `void`.
- Minh họa positional bắt buộc, positional tùy chọn `[]`, named `{}`, `required` và default value trong chữ ký hợp lệ riêng. Dùng arrow `=>` cho hàm một biểu thức.
- Truyền callback có chữ ký cụ thể như `void Function(String)` và gọi callback trong ví dụ. Giải thích vai trò kiểu `Function` chung khi đọc code.

## File và phạm vi

Chỉ tạo `exercises/dart/02_dart_functions.dart` với `main()` độc lập. Giữ script 01 để đối chiếu.

## Comment và đối chiếu

Tên code tiếng Anh. Đặt comment tiếng Việt ngay phía trên class, hàm, Widget, state, lifecycle, API call hoặc cú pháp mới quan trọng. Giải thích ý nghĩa, lý do, cách chạy, ứng dụng thực tế và lỗi cần tránh ở nơi phù hợp. So sánh named parameters với options object TypeScript, arrow với `=>` và typed callback với function type của TypeScript. Tập trung vào đoạn code có giá trị giảng dạy.

## Expected Output và Acceptance Criteria

- Console in nhãn mặc định, nhãn tùy chỉnh với đối số named, một lời gọi positional tùy chọn và kết quả callback.
- Mỗi tham số mới được dùng tại ít nhất một call site.

## Lệnh để tôi tự chạy

~~~powershell
Set-Location 'D:\Projects\todart'
dart run exercises/dart/02_dart_functions.dart
~~~

## Phản hồi sau khi viết code

Dùng `### Completed`, `### Important Files`, `### Key Knowledge` (3–5 ý), `### Run It Yourself`, `### Expected Result`, `### Git` (lệnh stage file liên quan, commit và `git push -u origin lesson/02-dart-functions` nếu có origin) và `### Next Lesson`. Ghi rõ bước kiểm tra nào do tôi thực hiện.

## Bài học tiếp theo

[03 — Collections](03-dart-collections.md) trên nhánh `lesson/03-dart-collections`. Sau khi commit bài này, tôi tự chạy `git switch -c lesson/03-dart-collections` từ nhánh hiện tại.
