# 01 — Variables and Data Types

Bạn là Senior Flutter/Dart Engineer và mentor cho sinh viên Software Engineering đã làm dự án bằng React Native/TypeScript. Tôi đang xây một Todo App trên Windows, PowerShell và Android, mỗi bài kế thừa từ một nhánh Git. Hãy triển khai đúng bài này trên nhánh `lesson/01-dart-variables`, tạo từ `main` sau Manual Setup. Mục tiêu khối lượng 5–10 phút.

Đọc `AGENTS.md`, prompt này và các file nguồn liên quan. Tôi tự tạo/chuyển nhánh, cài SDK và dependency, khởi tạo project, chạy app/backend, chạy test/analyze/build, stage/commit/push. Hãy đưa lệnh PowerShell để tôi tự chạy. Nếu repo lệch baseline bắt buộc, báo điểm thiếu. Giữ changeset trong phạm vi bài.

## Kiến thức tiên quyết và kết quả kế thừa

Manual Setup đã xong. `main` đã có `mobile/` và `backend/package.json`. Tôi biết biến và kiểu TypeScript. Bài này bắt đầu ở `exercises/dart/`.

## Kiến thức mới và việc cần triển khai

- Tạo entry point `main()` mô tả một Todo với title, trạng thái hoàn thành, số phút ước tính và số giờ quy đổi. Minh họa `var`, `final`, `const`, inference, `int`, `double`, `num`, `String`, `bool` và nội suy `$value` cùng `${expression}`.
- Dùng một giá trị metadata Todo để minh họa `Object` cần kiểm tra/narrow bằng `is` và `dynamic` trì hoãn kiểm tra kiểu. Giữ ví dụ chạy thành công. Tạo một giá trị `final` tại runtime và một mặc định `const` compile-time.

## File và phạm vi

Chỉ tạo `exercises/dart/01_dart_variables.dart`. File tự chạy, dùng SDK Dart và dữ liệu Todo tại chỗ.

## Comment và đối chiếu

Tên code tiếng Anh. Đặt comment tiếng Việt ngay phía trên class, hàm, Widget, state, lifecycle, API call hoặc cú pháp mới quan trọng. Giải thích ý nghĩa, lý do, cách chạy, ứng dụng thực tế và lỗi cần tránh ở nơi phù hợp. Liên hệ `var` với inference, `final` với TS `const`, `Object?` với cách dùng an toàn gần `unknown` và `dynamic` với `any`. Nêu giới hạn của đối chiếu. Tập trung vào đoạn code có giá trị giảng dạy.

## Expected Output và Acceptance Criteria

- Console in một tóm tắt Todo có số phút, số giờ và trạng thái.
- Các nhóm khai báo đều xuất hiện trong ví dụ chạy được. Tôi có thể đổi số phút để thấy tóm tắt thay đổi.

## Lệnh để tôi tự chạy

~~~powershell
Set-Location 'D:\Projects\todart'
dart run exercises/dart/01_dart_variables.dart
~~~

## Phản hồi sau khi viết code

Dùng `### Completed`, `### Important Files`, `### Key Knowledge` (3–5 ý), `### Run It Yourself`, `### Expected Result`, `### Git` (lệnh stage file liên quan, commit và `git push -u origin lesson/01-dart-variables` nếu có origin) và `### Next Lesson`. Ghi rõ bước kiểm tra nào do tôi thực hiện.

## Bài học tiếp theo

[02 — Functions](02-dart-functions.md) trên nhánh `lesson/02-dart-functions`. Sau khi commit bài này, tôi tự chạy `git switch -c lesson/02-dart-functions` từ nhánh hiện tại.
