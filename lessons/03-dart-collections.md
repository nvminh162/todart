# 03 — Collections

Bạn là Senior Flutter/Dart Engineer và mentor cho sinh viên Software Engineering đã làm dự án bằng React Native/TypeScript. Tôi đang xây một Todo App trên Windows, PowerShell và Android, mỗi bài kế thừa từ một nhánh Git. Hãy triển khai đúng bài này trên nhánh `lesson/03-dart-collections`, tạo từ `lesson/02-dart-functions`. Mục tiêu khối lượng 5–10 phút.

Đọc `AGENTS.md`, prompt này và các file nguồn liên quan. Tôi tự tạo/chuyển nhánh, cài SDK và dependency, khởi tạo project, chạy app/backend, chạy test/analyze/build, stage/commit/push. Hãy đưa lệnh PowerShell để tôi tự chạy. Nếu repo lệch baseline bắt buộc, báo điểm thiếu. Giữ changeset trong phạm vi bài.

## Kiến thức tiên quyết và kết quả kế thừa

Hai script đầu đã có dữ liệu Todo, hàm có chữ ký kiểu rõ và callback. Tôi đã quen với `Array.map`, `filter` và `find` trong JavaScript.

## Kiến thức mới và việc cần triển khai

- Tạo một `List` nhỏ các Todo có id, title, category và trạng thái ưu tiên/hoàn thành. Dùng `Map` để đếm theo category và `Set` để lấy category duy nhất.
- Dùng `map`, `where`, `firstWhere` có fallback an toàn, `any` và `every`. Minh họa `Iterable` lazy và lúc dùng `toList()`.
- Dùng spread để tạo bản sao trước `sort`, rồi dùng collection `if` và `for` để dựng danh sách dòng tóm tắt.

## File và phạm vi

Chỉ tạo `exercises/dart/03_dart_collections.dart` với `main()` tự chạy, giữ các script cũ.

## Comment và đối chiếu

Tên code tiếng Anh. Đặt comment tiếng Việt ngay phía trên class, hàm, Widget, state, lifecycle, API call hoặc cú pháp mới quan trọng. Giải thích ý nghĩa, lý do, cách chạy, ứng dụng thực tế và lỗi cần tránh ở nơi phù hợp. Đối chiếu `where` với `filter`, `firstWhere` với `find`, `any/every` với `some/every` và nêu `List.sort` sửa list tại chỗ. Tập trung vào đoạn code có giá trị giảng dạy.

## Expected Output và Acceptance Criteria

- In list đã lọc, kết quả tìm thấy và không tìm thấy, số lượng theo category và các kết quả Boolean.
- Chạy được cả nhánh fallback, danh sách gốc giữ nguyên thứ tự sau khi sort bản sao.

## Lệnh để tôi tự chạy

~~~powershell
Set-Location 'D:\Projects\todart'
dart run exercises/dart/03_dart_collections.dart
~~~

## Phản hồi sau khi viết code

Dùng `### Completed`, `### Important Files`, `### Key Knowledge` (3–5 ý), `### Run It Yourself`, `### Expected Result`, `### Git` (lệnh stage file liên quan, commit và `git push -u origin lesson/03-dart-collections` nếu có origin) và `### Next Lesson`. Ghi rõ bước kiểm tra nào do tôi thực hiện.

## Bài học tiếp theo

[04 — Null Safety](04-dart-null-safety.md) trên nhánh `lesson/04-dart-null-safety`. Sau khi commit bài này, tôi tự chạy `git switch -c lesson/04-dart-null-safety` từ nhánh hiện tại.
