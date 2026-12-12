# 21 — Create Task

Bạn là Senior Flutter/Dart Engineer và mentor cho sinh viên Software Engineering đã làm dự án bằng React Native/TypeScript. Tôi đang xây một Todo App trên Windows, PowerShell và Android, mỗi bài kế thừa từ một nhánh Git. Hãy triển khai đúng bài này trên nhánh `lesson/21-flutter-create`, tạo từ `lesson/20-flutter-riverpod`. Mục tiêu khối lượng 15–30 phút.

Đọc `AGENTS.md`, prompt này và các file nguồn liên quan. Tôi tự tạo/chuyển nhánh, cài SDK và dependency, khởi tạo project, chạy app/backend, chạy test/analyze/build, stage/commit/push. Hãy đưa lệnh PowerShell để tôi tự chạy. Nếu repo lệch baseline bắt buộc, báo điểm thiếu. Giữ changeset trong phạm vi bài.

## Kiến thức tiên quyết và kết quả kế thừa

Bài 20 đã có TaskApi GET, TaskList trên Riverpod, trạng thái async, manual token và form local từ bài 13. `POST /tasks` đã có trong `backend/openapi.json`.

## Kiến thức mới và việc cần triển khai

- Nối form tạo task với `TaskApi.createTask`. Gửi `title` đã trim, `description` tùy chọn và priority nếu form có input. Owner/ID/timestamps do backend cấp. Parse `data` thành Task.
- Validate form, giữ nút loading và chặn submit trùng. Thành công invalidate task list, pop form và hiển thị success SnackBar ở context còn sống. Lỗi mạng/validation giữ input và trả nút về trạng thái sẵn sàng.

## File và phạm vi

Sửa `mobile/lib/services/task_api.dart`, TaskFormScreen, task providers và các route/list callbacks thực sự cần cho create. Giữ query và API contract hiện tại.

## Comment và đối chiếu

Tên code tiếng Anh. Đặt comment tiếng Việt ngay phía trên class, hàm, Widget, state, lifecycle, API call hoặc cú pháp mới quan trọng. Giải thích ý nghĩa, lý do, cách chạy, ứng dụng thực tế và lỗi cần tránh ở nơi phù hợp. Đối chiếu submit state với React Hook Form mutation/TanStack Query và invalidation với `invalidateQueries`, kèm mounted guard khi hoàn tất async. Tập trung vào đoạn code có giá trị giảng dạy.

## Expected Output và Acceptance Criteria

- Tạo hợp lệ gọi POST một lần, trở lại danh sách thấy task do SQLite sinh ID. Khởi động lại app vẫn thấy task.
- Title chỉ có khoảng trắng không gọi POST. Server lỗi giữ bản nháp và hiển thị feedback. Tap nhanh không tạo nhiều task.

## Lệnh để tôi tự chạy

Giữ server bài 16 đang chạy trong terminal riêng (`npm.cmd start` từ `backend/`). Giữ Galaxy kết nối RDB theo [setup Android](00-manual-setup.md#kết-nối-galaxy-s24-qua-rdb). Chạy `adb reverse` cho Galaxy để app gọi cổng 3000 của Windows. Trên Windows, mở `http://localhost:3000/docs`, đăng nhập demo qua `POST /auth/login` và lấy `data.accessToken`.

~~~powershell
Set-Location 'D:\Projects\todart\mobile'
adb devices -l
$androidDeviceId = Read-Host 'Dan dung ID Galaxy tu danh sach'
adb -s $androidDeviceId reverse tcp:3000 tcp:3000
if ($LASTEXITCODE -ne 0) { throw 'Kiem tra ket noi RDB va ID Galaxy, roi chay lai.' }
$demoToken = Read-Host 'Dan access token demo'
try {
  flutter run -d $androidDeviceId --dart-define=API_BASE_URL=http://127.0.0.1:3000/api/v1 "--dart-define=DEMO_ACCESS_TOKEN=$demoToken"
} finally {
  Remove-Variable demoToken -ErrorAction SilentlyContinue
}
~~~

Token này dùng cho phiên debug local. Giữ token khỏi source, cấu hình được commit và APK chia sẻ.

## Phản hồi sau khi viết code

Dùng `### Completed`, `### Important Files`, `### Key Knowledge` (3–5 ý), `### Run It Yourself`, `### Expected Result`, `### Git` (lệnh stage file liên quan, commit và `git push -u origin lesson/21-flutter-create` nếu có origin) và `### Next Lesson`. Ghi rõ bước kiểm tra nào do tôi thực hiện.

## Bài học tiếp theo

[22 — Update Task](22-flutter-update.md) trên nhánh `lesson/22-flutter-update`. Sau khi commit bài này, tôi tự chạy `git switch -c lesson/22-flutter-update` từ nhánh hiện tại.
