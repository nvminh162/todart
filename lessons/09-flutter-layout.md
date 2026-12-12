# 09 — Layout

Bạn là Senior Flutter/Dart Engineer và mentor cho sinh viên Software Engineering đã làm dự án bằng React Native/TypeScript. Tôi đang xây một Todo App trên Windows, PowerShell và Android, mỗi bài kế thừa từ một nhánh Git. Hãy triển khai đúng bài này trên nhánh `lesson/09-flutter-layout`, tạo từ `lesson/08-flutter-widget`. Mục tiêu khối lượng 10–15 phút.

Đọc `AGENTS.md`, prompt này và các file nguồn liên quan. Tôi tự tạo/chuyển nhánh, cài SDK và dependency, khởi tạo project, chạy app/backend, chạy test/analyze/build, stage/commit/push. Hãy đưa lệnh PowerShell để tôi tự chạy. Nếu repo lệch baseline bắt buộc, báo điểm thiếu. Giữ changeset trong phạm vi bài.

## Kiến thức tiên quyết và kết quả kế thừa

Bài 08 đã có `TodoApp`, `TaskListScreen`, model immutable và fixtures. Tôi đã dùng Flexbox trong React Native.

## Kiến thức mới và việc cần triển khai

- Dựng header tóm tắt và phần danh sách Todo bằng `Column`, `Row`, `Padding`, `SizedBox`, `Alignment`. Dùng `Stack` và `Positioned` cho badge trên header hoặc task.
- Dùng `Expanded` để vùng task nhận chiều cao còn lại theo trục dọc và `Flexible` cho đoạn title/nội dung trong một hàng. Tạo chỗ cuộn có kích thước hữu hạn để tiêu đề dài hay màn hình nhỏ không overflow.
- Giải thích parent truyền constraints xuống, child chọn size, parent đặt vị trí. Dữ liệu vẫn là fixtures.

## File và phạm vi

Sửa `mobile/lib/screens/task_list_screen.dart` và có thể chỉnh một title fixture dài trong `mobile/lib/data/demo_tasks.dart` để minh họa. Chưa tách shared Widgets.

## Comment và đối chiếu

Tên code tiếng Anh. Đặt comment tiếng Việt ngay phía trên class, hàm, Widget, state, lifecycle, API call hoặc cú pháp mới quan trọng. Giải thích ý nghĩa, lý do, cách chạy, ứng dụng thực tế và lỗi cần tránh ở nơi phù hợp. So sánh Flexbox RN với `Row`/`Column`, main/cross axis và `flex`. Chỉ ra lỗi dùng Expanded theo trục đang có constraints không giới hạn. Tập trung vào đoạn code có giá trị giảng dạy.

## Expected Output và Acceptance Criteria

- Header và nhiều task hiện đúng trên Android, title dài wrap hoặc ellipsis hợp lý.
- Danh sách cuộn được. Badge đặt đúng vị trí và màn hình hẹp không xuất hiện RenderFlex overflow.

## Lệnh để tôi tự chạy

~~~powershell
Set-Location 'D:\Projects\todart\mobile'
flutter run
~~~

## Phản hồi sau khi viết code

Dùng `### Completed`, `### Important Files`, `### Key Knowledge` (3–5 ý), `### Run It Yourself`, `### Expected Result`, `### Git` (lệnh stage file liên quan, commit và `git push -u origin lesson/09-flutter-layout` nếu có origin) và `### Next Lesson`. Ghi rõ bước kiểm tra nào do tôi thực hiện.

## Bài học tiếp theo

[10 — Local State](10-flutter-state.md) trên nhánh `lesson/10-flutter-state`. Sau khi commit bài này, tôi tự chạy `git switch -c lesson/10-flutter-state` từ nhánh hiện tại.
