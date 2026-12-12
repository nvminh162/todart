# 11 — Widget Lifecycle

Bạn là Senior Flutter/Dart Engineer và mentor cho sinh viên Software Engineering đã làm dự án bằng React Native/TypeScript. Tôi đang xây một Todo App trên Windows, PowerShell và Android, mỗi bài kế thừa từ một nhánh Git. Hãy triển khai đúng bài này trên nhánh `lesson/11-flutter-lifecycle`, tạo từ `lesson/10-flutter-state`. Mục tiêu khối lượng 10–15 phút.

Đọc `AGENTS.md`, prompt này và các file nguồn liên quan. Tôi tự tạo/chuyển nhánh, cài SDK và dependency, khởi tạo project, chạy app/backend, chạy test/analyze/build, stage/commit/push. Hãy đưa lệnh PowerShell để tôi tự chạy. Nếu repo lệch baseline bắt buộc, báo điểm thiếu. Giữ changeset trong phạm vi bài.

## Kiến thức tiên quyết và kết quả kế thừa

Bài 10 đã có màn hình Stateful với danh sách, toggle và completion count. Tôi biết `useEffect`, dependency array và cleanup.

## Kiến thức mới và việc cần triển khai

- Cho màn hình task sở hữu `ScrollController`, khởi tạo một lần trong `initState` và gắn vào vùng cuộn. `dispose` controller trước khi gọi super.
- Dùng một widget tóm tắt nhận count để minh họa lifecycle. Đọc inherited theme trong `didChangeDependencies` hoặc `build`, log một lần khi dependency đổi, và so sánh count cũ/mới trong `didUpdateWidget`. Giữ `build` đồng bộ, chỉ dựng UI.
- Minh họa `mounted` sau một tác vụ local ngắn vào lần khởi tạo, trước cập nhật UI hoặc log phụ thuộc vào widget. Giữ demo lifecycle gọn, tái sử dụng count hiện có.

## File và phạm vi

Sửa `mobile/lib/screens/task_list_screen.dart`. Có thể để summary widget riêng trong cùng file. Giữ toggle, bố cục và dữ liệu local.

## Comment và đối chiếu

Tên code tiếng Anh. Đặt comment tiếng Việt ngay phía trên class, hàm, Widget, state, lifecycle, API call hoặc cú pháp mới quan trọng. Giải thích ý nghĩa, lý do, cách chạy, ứng dụng thực tế và lỗi cần tránh ở nơi phù hợp. Đối chiếu `initState` với effect chạy lúc mount, `didChangeDependencies`/`didUpdateWidget` với thay đổi dependency và cleanup với `dispose`. Giải thích lifecycle Flutter không khớp từng hook theo tỷ lệ một-một. Tập trung vào đoạn code có giá trị giảng dạy.

## Expected Output và Acceptance Criteria

- Toggle đổi count và quan sát được thứ tự callback liên quan qua log debug.
- Scroll vẫn hoạt động. Rời widget trước khi async hoàn tất không dẫn đến thao tác trên State đã dispose.

## Lệnh để tôi tự chạy

~~~powershell
Set-Location 'D:\Projects\todart\mobile'
flutter run
~~~

## Phản hồi sau khi viết code

Dùng `### Completed`, `### Important Files`, `### Key Knowledge` (3–5 ý), `### Run It Yourself`, `### Expected Result`, `### Git` (lệnh stage file liên quan, commit và `git push -u origin lesson/11-flutter-lifecycle` nếu có origin) và `### Next Lesson`. Ghi rõ bước kiểm tra nào do tôi thực hiện.

## Bài học tiếp theo

[12 — Reusable Widgets](12-flutter-components.md) trên nhánh `lesson/12-flutter-components`. Sau khi commit bài này, tôi tự chạy `git switch -c lesson/12-flutter-components` từ nhánh hiện tại.
