# 28 — Complete and Polish Application

Bạn là Senior Flutter/Dart Engineer và mentor cho sinh viên Software Engineering đã làm dự án bằng React Native/TypeScript. Tôi đang xây một Todo App trên Windows, PowerShell và Android, mỗi bài kế thừa từ một nhánh Git. Hãy triển khai đúng bài này trên nhánh `lesson/28-flutter-polish`, tạo từ `lesson/27-flutter-architecture`. Mục tiêu khối lượng 15–30 phút.

Đọc `AGENTS.md`, prompt này và các file nguồn liên quan. Tôi tự tạo/chuyển nhánh, cài SDK và dependency, khởi tạo project, chạy app/backend, chạy test/analyze/build, stage/commit/push. Hãy đưa lệnh PowerShell để tôi tự chạy. Nếu repo lệch baseline bắt buộc, báo điểm thiếu. Giữ changeset trong phạm vi bài.

## Kiến thức tiên quyết và kết quả kế thừa

Bài 27 đã dùng cấu trúc feature-first và repository/ViewModel với CRUD, auth, protected navigation. Backend đã có dashboard, categories và user profile.

## Kiến thức mới và việc cần triển khai

- Dùng `GET /dashboard/summary` hiển thị total, todo, inProgress và done từ SQLite. Tạo loading/empty/error state gọn, làm mới dashboard sau mutation task.
- Hoàn thiện categories bằng GET/POST/PATCH/DELETE, input validation, Dialog khi xóa. Gắn/chỉnh category từ Task form qua `categoryId` (gửi null khi bỏ category) và dùng lựa chọn thật trong filter. Sau xóa category, cập nhật các lựa chọn cùng danh sách/chi tiết, các task vẫn còn. Hoàn thiện form với priority và due date tùy chọn. Dùng `showDatePicker`, chuyển giờ local sang ISO-8601 UTC khi lưu và hiển thị theo local. Khi xóa hạn gửi `dueDate:null`.
- Dùng `GET /users/me` và `PATCH /users/me` đổi display name, giữ email hiển thị và cập nhật auth user. Hoàn thiện bottom nav Dashboard/Tasks/Profile, có lối vào Categories. Cho chọn light/dark/system trong phiên, phản hồi bằng SnackBar/Dialog. Dùng layout responsive theo constraints cho thiết bị nhỏ và rộng.

## File và phạm vi

Tạo/hoàn thiện features dashboard, categories, profile trong `mobile/lib/features/`, cập nhật Task form/query, router/theme, provider và shared widgets khi trực tiếp phục vụ các luồng trên. Dùng contract backend đã có.

## Comment và đối chiếu

Tên code tiếng Anh. Đặt comment tiếng Việt ngay phía trên class, hàm, Widget, state, lifecycle, API call hoặc cú pháp mới quan trọng. Giải thích ý nghĩa, lý do, cách chạy, ứng dụng thực tế và lỗi cần tránh ở nơi phù hợp. Đối chiếu thiết kế theo width với `useWindowDimensions`, theme tokens và query invalidation với RN/TanStack Query. Tập trung vào đoạn code có giá trị giảng dạy.

## Expected Output và Acceptance Criteria

- Dashboard tăng/giảm theo thao tác task. Tạo/sửa/xóa category, gắn task và lọc category hoạt động. Xóa category giữ task. Sửa priority, đặt hoặc xóa due date vẫn đúng sau reload.
- Đổi tên hiển thị thành công và đọc lại từ backend. Theme đổi đúng, tab hoạt động, form dùng được trên màn hình hẹp.

## Lệnh để tôi tự chạy

Giữ server bài 16 đang chạy trong terminal riêng (`npm.cmd start` từ `backend/`). Giữ Galaxy kết nối RDB theo [setup Android](00-manual-setup.md#kết-nối-galaxy-s24-qua-rdb). Chạy `adb reverse` cho Galaxy để app gọi cổng 3000 của Windows.

~~~powershell
Set-Location 'D:\Projects\todart\mobile'
adb devices -l
$androidDeviceId = Read-Host 'Dan dung ID Galaxy tu danh sach'
adb -s $androidDeviceId reverse tcp:3000 tcp:3000
if ($LASTEXITCODE -ne 0) { throw 'Kiem tra ket noi RDB va ID Galaxy, roi chay lai.' }
flutter run -d $androidDeviceId --dart-define=API_BASE_URL=http://127.0.0.1:3000/api/v1
~~~

## Phản hồi sau khi viết code

Dùng `### Completed`, `### Important Files`, `### Key Knowledge` (3–5 ý), `### Run It Yourself`, `### Expected Result`, `### Git` (lệnh stage file liên quan, commit và `git push -u origin lesson/28-flutter-polish` nếu có origin) và `### Next Lesson`. Ghi rõ bước kiểm tra nào do tôi thực hiện.

## Bài học tiếp theo

[29 — Testing and Debugging](29-flutter-testing.md) trên nhánh `lesson/29-flutter-testing`. Sau khi commit bài này, tôi tự chạy `git switch -c lesson/29-flutter-testing` từ nhánh hiện tại.
