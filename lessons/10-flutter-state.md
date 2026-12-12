# 10 — Local State

Bạn là Senior Flutter/Dart Engineer và mentor cho sinh viên Software Engineering đã làm dự án bằng React Native/TypeScript. Tôi đang xây một Todo App trên Windows, PowerShell và Android, mỗi bài kế thừa từ một nhánh Git. Hãy triển khai đúng bài này trên nhánh `lesson/10-flutter-state`, tạo từ `lesson/09-flutter-layout`. Mục tiêu khối lượng 10–15 phút.

Đọc `AGENTS.md`, prompt này và các file nguồn liên quan. Tôi tự tạo/chuyển nhánh, cài SDK và dependency, khởi tạo project, chạy app/backend, chạy test/analyze/build, stage/commit/push. Hãy đưa lệnh PowerShell để tôi tự chạy. Nếu repo lệch baseline bắt buộc, báo điểm thiếu. Giữ changeset trong phạm vi bài.

## Kiến thức tiên quyết và kết quả kế thừa

Bài 09 đã có layout Todo với header và fixtures tĩnh. Model `Task` có `copyWith` và status enum. Tôi quen `useState`.

## Kiến thức mới và việc cần triển khai

- Chuyển màn hình sang `StatefulWidget` và `State`, giữ một bản list thuộc màn hình. Dùng `setState` đồng bộ khi toggle một task giữa done và todo, thay phần tử qua `copyWith` và tính completion count từ cùng list.
- Giữ widget chỉ hiển thị dữ liệu ở dạng Stateless khi có ích. Thêm comment về rebuild, state còn tồn tại qua rebuild và state mất khi process kết thúc.

## File và phạm vi

Sửa `mobile/lib/screens/task_list_screen.dart`, tái sử dụng `models/` và local fixtures. Tập trung vào toggle và count.

## Comment và đối chiếu

Tên code tiếng Anh. Đặt comment tiếng Việt ngay phía trên class, hàm, Widget, state, lifecycle, API call hoặc cú pháp mới quan trọng. Giải thích ý nghĩa, lý do, cách chạy, ứng dụng thực tế và lỗi cần tránh ở nơi phù hợp. Đối chiếu `setState` với `useState`, mutable State object với immutable Task và tránh thay đổi state từ `build`. Tập trung vào đoạn code có giá trị giảng dạy.

## Expected Output và Acceptance Criteria

- Bấm vào checkbox/status đổi đúng task và số lượng hoàn thành ngay.
- Nhiều lần toggle không sửa list fixtures hay task lân cận. Mở lại app sau khi process mất dùng fixtures như ban đầu.

## Lệnh để tôi tự chạy

~~~powershell
Set-Location 'D:\Projects\todart\mobile'
flutter run
~~~

## Phản hồi sau khi viết code

Dùng `### Completed`, `### Important Files`, `### Key Knowledge` (3–5 ý), `### Run It Yourself`, `### Expected Result`, `### Git` (lệnh stage file liên quan, commit và `git push -u origin lesson/10-flutter-state` nếu có origin) và `### Next Lesson`. Ghi rõ bước kiểm tra nào do tôi thực hiện.

## Bài học tiếp theo

[11 — Widget Lifecycle](11-flutter-lifecycle.md) trên nhánh `lesson/11-flutter-lifecycle`. Sau khi commit bài này, tôi tự chạy `git switch -c lesson/11-flutter-lifecycle` từ nhánh hiện tại.
