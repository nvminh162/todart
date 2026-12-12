# 15 — Theme and UI

Bạn là Senior Flutter/Dart Engineer và mentor cho sinh viên Software Engineering đã làm dự án bằng React Native/TypeScript. Tôi đang xây một Todo App trên Windows, PowerShell và Android, mỗi bài kế thừa từ một nhánh Git. Hãy triển khai đúng bài này trên nhánh `lesson/15-flutter-theme`, tạo từ `lesson/14-flutter-navigation`. Mục tiêu khối lượng 10–15 phút.

Đọc `AGENTS.md`, prompt này và các file nguồn liên quan. Tôi tự tạo/chuyển nhánh, cài SDK và dependency, khởi tạo project, chạy app/backend, chạy test/analyze/build, stage/commit/push. Hãy đưa lệnh PowerShell để tôi tự chạy. Nếu repo lệch baseline bắt buộc, báo điểm thiếu. Giữ changeset trong phạm vi bài.

## Kiến thức tiên quyết và kết quả kế thừa

Bài 14 đã có ba tab, task detail theo ID và form, state local dùng chung. Tôi đã dùng color tokens và dark theme trong React Native.

## Kiến thức mới và việc cần triển khai

- Dùng `ThemeData` Material 3 và `ColorScheme.fromSeed` cho light/dark, cấu hình app chọn theo hệ thống. Dùng `Theme.of(context).textTheme` và màu semantic cho AppBar, task, button, navigation và form.
- Hoàn thiện UI Todo local, giữ spacing/tap target đọc được trên Android. Dùng lại shared widgets sẵn có, tránh màu cứng làm chữ khó đọc trong dark mode.

## File và phạm vi

Tạo `mobile/lib/app_theme.dart`, sửa `mobile/lib/main.dart` cùng Widgets hoặc screens trực tiếp dùng theme. Giữ routes, actions và model hiện có.

## Comment và đối chiếu

Tên code tiếng Anh. Đặt comment tiếng Việt ngay phía trên class, hàm, Widget, state, lifecycle, API call hoặc cú pháp mới quan trọng. Giải thích ý nghĩa, lý do, cách chạy, ứng dụng thực tế và lỗi cần tránh ở nơi phù hợp. Đối chiếu ThemeData/ColorScheme với theme provider và design tokens của RN. Giải thích màu nền/chữ semantic và Theme lookup theo context. Tập trung vào đoạn code có giá trị giảng dạy.

## Expected Output và Acceptance Criteria

- Đổi Android Light/Dark làm màn hình, form và tab đổi màu nhất quán, text đọc được.
- Vẫn tạo, toggle, xem chi tiết và chuyển tab với local data. Đây là checkpoint app trước REST API.

## Lệnh để tôi tự chạy

~~~powershell
Set-Location 'D:\Projects\todart\mobile'
flutter run
~~~

## Phản hồi sau khi viết code

Dùng `### Completed`, `### Important Files`, `### Key Knowledge` (3–5 ý), `### Run It Yourself`, `### Expected Result`, `### Git` (lệnh stage file liên quan, commit và `git push -u origin lesson/15-flutter-theme` nếu có origin) và `### Next Lesson`. Ghi rõ bước kiểm tra nào do tôi thực hiện.

## Bài học tiếp theo

[16 — Complete Node.js Backend](16-nodejs-backend.md) trên nhánh `lesson/16-nodejs-backend`. Sau khi commit bài này, tôi tự chạy `git switch -c lesson/16-nodejs-backend` từ nhánh hiện tại.
