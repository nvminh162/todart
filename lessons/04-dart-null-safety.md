# 04 — Null Safety

Bạn là Senior Flutter/Dart Engineer và mentor cho sinh viên Software Engineering đã làm dự án bằng React Native/TypeScript. Tôi đang xây một Todo App trên Windows, PowerShell và Android, mỗi bài kế thừa từ một nhánh Git. Hãy triển khai đúng bài này trên nhánh `lesson/04-dart-null-safety`, tạo từ `lesson/03-dart-collections`. Mục tiêu khối lượng 5–10 phút.

Đọc `AGENTS.md`, prompt này và các file nguồn liên quan. Tôi tự tạo/chuyển nhánh, cài SDK và dependency, khởi tạo project, chạy app/backend, chạy test/analyze/build, stage/commit/push. Hãy đưa lệnh PowerShell để tôi tự chạy. Nếu repo lệch baseline bắt buộc, báo điểm thiếu. Giữ changeset trong phạm vi bài.

## Kiến thức tiên quyết và kết quả kế thừa

Bài 03 đã xử lý danh sách và trường tùy chọn xuất hiện tự nhiên trong Todo. Tôi biết union với null/undefined và optional chaining trong TypeScript.

## Kiến thức mới và việc cần triển khai

- Dùng `String`/ `String?` và `DateTime?` cho title, description và due date. Minh họa `?.`, `??`, `??=` và null-aware cascade `?..` trên một đối tượng draft có thể vắng mặt.
- Minh họa type promotion sau null check. Giải thích `!` thực sự kiểm tra lúc chạy và chỉ dùng trong ví dụ có invariant rõ. Cho `late` một ví dụ được khởi tạo trước khi đọc, kèm giải thích `LateInitializationError`. Tránh viết demo chính bị crash.

## File và phạm vi

Chỉ tạo `exercises/dart/04_dart_null_safety.dart` với `main()` tự chạy. Dùng draft tối giản để minh họa cascade.

## Comment và đối chiếu

Tên code tiếng Anh. Đặt comment tiếng Việt ngay phía trên class, hàm, Widget, state, lifecycle, API call hoặc cú pháp mới quan trọng. Giải thích ý nghĩa, lý do, cách chạy, ứng dụng thực tế và lỗi cần tránh ở nơi phù hợp. So sánh `String?` với `string | null`, `?.`/`??` với TypeScript và phân biệt post-fix `!` Dart với TS non-null assertion đã bị xóa lúc compile. Tập trung vào đoạn code có giá trị giảng dạy.

## Expected Output và Acceptance Criteria

- Console thể hiện task có và thiếu description/due date, fallback, giá trị gán với `??=` và cả hai nhánh của cascade.
- Có comment về lỗi truy cập null, ép non-null sai và đọc `late` quá sớm.

## Lệnh để tôi tự chạy

~~~powershell
Set-Location 'D:\Projects\todart'
dart run exercises/dart/04_dart_null_safety.dart
~~~

## Phản hồi sau khi viết code

Dùng `### Completed`, `### Important Files`, `### Key Knowledge` (3–5 ý), `### Run It Yourself`, `### Expected Result`, `### Git` (lệnh stage file liên quan, commit và `git push -u origin lesson/04-dart-null-safety` nếu có origin) và `### Next Lesson`. Ghi rõ bước kiểm tra nào do tôi thực hiện.

## Bài học tiếp theo

[05 — Object-Oriented Programming](05-dart-oop.md) trên nhánh `lesson/05-dart-oop`. Sau khi commit bài này, tôi tự chạy `git switch -c lesson/05-dart-oop` từ nhánh hiện tại.
