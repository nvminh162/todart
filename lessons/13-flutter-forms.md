# 13 — Forms and Input

Bạn là Senior Flutter/Dart Engineer và mentor cho sinh viên Software Engineering đã làm dự án bằng React Native/TypeScript. Tôi đang xây một Todo App trên Windows, PowerShell và Android, mỗi bài kế thừa từ một nhánh Git. Hãy triển khai đúng bài này trên nhánh `lesson/13-flutter-forms`, tạo từ `lesson/12-flutter-components`. Mục tiêu khối lượng 10–15 phút.

Đọc `AGENTS.md`, prompt này và các file nguồn liên quan. Tôi tự tạo/chuyển nhánh, cài SDK và dependency, khởi tạo project, chạy app/backend, chạy test/analyze/build, stage/commit/push. Hãy đưa lệnh PowerShell để tôi tự chạy. Nếu repo lệch baseline bắt buộc, báo điểm thiếu. Giữ changeset trong phạm vi bài.

## Kiến thức tiên quyết và kết quả kế thừa

Bài 12 đã tách TaskCard, TaskList, PrimaryButton, còn TaskListScreen sở hữu local state. Tôi đã quen form validation và state trong React Native.

## Kiến thức mới và việc cần triển khai

- Thêm form tạo task với `Form`, `GlobalKey<FormState>` ổn định, `TextFormField` cho title, `TextField` cho description tùy chọn và `TextEditingController` cho input cần đọc. Trim title, từ chối rỗng hoặc quá 120 ký tự, đưa focus sang mô tả khi submit từ bàn phím. Giải phóng controller/FocusNode.
- Khi hợp lệ, trả draft title/description hoặc gọi callback rồi đưa task local vào danh sách với ID riêng, owner từ fixture, status todo, priority medium, timestamps UTC. Khi hủy, list giữ nguyên. Có thể dùng modal sheet lấy kết quả và kiểm tra mounted sau await.

## File và phạm vi

Tạo `mobile/lib/screens/task_form_screen.dart`, sửa `mobile/lib/screens/task_list_screen.dart` và dùng `PrimaryButton`. Không thêm API hay dependency.

## Comment và đối chiếu

Tên code tiếng Anh. Đặt comment tiếng Việt ngay phía trên class, hàm, Widget, state, lifecycle, API call hoặc cú pháp mới quan trọng. Giải thích ý nghĩa, lý do, cách chạy, ứng dụng thực tế và lỗi cần tránh ở nơi phù hợp. Đối chiếu controller và FocusNode với ref/input API trong RN, `FormState.validate()` với bước validation tường minh trước submit. Tập trung vào đoạn code có giá trị giảng dạy.

## Expected Output và Acceptance Criteria

- Title trống hoặc quá dài hiện lỗi. Title có khoảng trắng đầu/cuối được chuẩn hóa.
- Thêm task có/không mô tả đều thấy trên list, hủy form giữ nguyên list. Mở và đóng form nhiều lần không dùng controller đã dispose.

## Lệnh để tôi tự chạy

~~~powershell
Set-Location 'D:\Projects\todart\mobile'
flutter run
~~~

## Phản hồi sau khi viết code

Dùng `### Completed`, `### Important Files`, `### Key Knowledge` (3–5 ý), `### Run It Yourself`, `### Expected Result`, `### Git` (lệnh stage file liên quan, commit và `git push -u origin lesson/13-flutter-forms` nếu có origin) và `### Next Lesson`. Ghi rõ bước kiểm tra nào do tôi thực hiện.

## Bài học tiếp theo

[14 — Navigation](14-flutter-navigation.md) trên nhánh `lesson/14-flutter-navigation`. Sau khi commit bài này, tôi tự chạy `git switch -c lesson/14-flutter-navigation` từ nhánh hiện tại.
