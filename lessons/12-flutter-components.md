# 12 — Reusable Widgets

Bạn là Senior Flutter/Dart Engineer và mentor cho sinh viên Software Engineering đã làm dự án bằng React Native/TypeScript. Tôi đang xây một Todo App trên Windows, PowerShell và Android, mỗi bài kế thừa từ một nhánh Git. Hãy triển khai đúng bài này trên nhánh `lesson/12-flutter-components`, tạo từ `lesson/11-flutter-lifecycle`. Mục tiêu khối lượng 10–15 phút.

Đọc `AGENTS.md`, prompt này và các file nguồn liên quan. Tôi tự tạo/chuyển nhánh, cài SDK và dependency, khởi tạo project, chạy app/backend, chạy test/analyze/build, stage/commit/push. Hãy đưa lệnh PowerShell để tôi tự chạy. Nếu repo lệch baseline bắt buộc, báo điểm thiếu. Giữ changeset trong phạm vi bài.

## Kiến thức tiên quyết và kết quả kế thừa

Bài 11 đã có `TaskListScreen` giữ list, ScrollController và summary có lifecycle minh họa. Tôi biết props, list key và callback trong React.

## Kiến thức mới và việc cần triển khai

- Tách `TaskCard` nhận một Task, callback toggle và callback mở chi tiết tùy chọn khi cần. Tách `TaskList` nhận dữ liệu, controller và callbacks, dùng `ListView.builder`, `ValueKey(task.id)` ở điểm danh sách nhận trực tiếp item.
- Tạo reusable `PrimaryButton` bọc control Material, dùng label và callback ở thao tác sẵn có như trở về đầu danh sách. Widget con nhận input qua constructor và gọi callback, màn hình tiếp tục sở hữu state.

## File và phạm vi

Tạo `mobile/lib/widgets/{task_card,task_list,primary_button}.dart` và chỉnh `mobile/lib/screens/task_list_screen.dart`. Bảo toàn style và hành vi local.

## Comment và đối chiếu

Tên code tiếng Anh. Đặt comment tiếng Việt ngay phía trên class, hàm, Widget, state, lifecycle, API call hoặc cú pháp mới quan trọng. Giải thích ý nghĩa, lý do, cách chạy, ứng dụng thực tế và lỗi cần tránh ở nơi phù hợp. Đối chiếu constructor named với props, `ValueKey` với React key, và `ListView.builder` với render-on-demand của `FlatList`. Tập trung vào đoạn code có giá trị giảng dạy.

## Expected Output và Acceptance Criteria

- Danh sách giữ đúng card và checkbox khi toggle hoặc cuộn. ScrollController vẫn do màn hình dispose.
- `TaskCard`, `TaskList` và `PrimaryButton` có API ngắn, mỗi widget thực sự được dùng trong app.

## Lệnh để tôi tự chạy

~~~powershell
Set-Location 'D:\Projects\todart\mobile'
flutter run
~~~

## Phản hồi sau khi viết code

Dùng `### Completed`, `### Important Files`, `### Key Knowledge` (3–5 ý), `### Run It Yourself`, `### Expected Result`, `### Git` (lệnh stage file liên quan, commit và `git push -u origin lesson/12-flutter-components` nếu có origin) và `### Next Lesson`. Ghi rõ bước kiểm tra nào do tôi thực hiện.

## Bài học tiếp theo

[13 — Forms and Input](13-flutter-forms.md) trên nhánh `lesson/13-flutter-forms`. Sau khi commit bài này, tôi tự chạy `git switch -c lesson/13-flutter-forms` từ nhánh hiện tại.
