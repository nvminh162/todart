# 22 — Update Task

Bạn là Senior Flutter/Dart Engineer và mentor cho sinh viên Software Engineering đã làm dự án bằng React Native/TypeScript. Tôi đang xây một Todo App trên Windows, PowerShell và Android, mỗi bài kế thừa từ một nhánh Git. Hãy triển khai đúng bài này trên nhánh `lesson/22-flutter-update`, tạo từ `lesson/21-flutter-create`. Mục tiêu khối lượng 15–30 phút.

Đọc `AGENTS.md`, prompt này và các file nguồn liên quan. Tôi tự tạo/chuyển nhánh, cài SDK và dependency, khởi tạo project, chạy app/backend, chạy test/analyze/build, stage/commit/push. Hãy đưa lệnh PowerShell để tôi tự chạy. Nếu repo lệch baseline bắt buộc, báo điểm thiếu. Giữ changeset trong phạm vi bài.

## Kiến thức tiên quyết và kết quả kế thừa

Bài 21 đã POST được task từ form và refresh bằng Riverpod. TaskApi có list, detail và create. Backend có cả PATCH field và PATCH status.

## Kiến thức mới và việc cần triển khai

- Thêm edit mode dùng lại form tạo với dữ liệu từ task hiện tại. Gọi `PATCH /tasks/:id` với field cho phép, gửi null khi xóa description. Có nút sửa từ chi tiết. Hủy trở lại mà không gửi request.
- Thêm đổi trạng thái với `PATCH /tasks/:id/status` và cập nhật done/todo từ checkbox hoặc control rõ ràng. Đợi server xác nhận trước khi phản ánh trạng thái cuối, chặn update trùng trên cùng task. Cập nhật hoặc invalidate list và detail khi thành công. Khi lỗi, giữ dữ liệu cũ và hiển thị feedback.

## File và phạm vi

Sửa TaskApi, TaskFormScreen, task detail, TaskCard/List và task provider hoặc route liên quan. Giữ POST và khả năng retry của các bài trước.

## Comment và đối chiếu

Tên code tiếng Anh. Đặt comment tiếng Việt ngay phía trên class, hàm, Widget, state, lifecycle, API call hoặc cú pháp mới quan trọng. Giải thích ý nghĩa, lý do, cách chạy, ứng dụng thực tế và lỗi cần tránh ở nơi phù hợp. Đối chiếu edit form và PATCH DTO với partial update TypeScript, so sánh cập nhật sau server-confirmation với mutation trong TanStack Query. Tập trung vào đoạn code có giá trị giảng dạy.

## Expected Output và Acceptance Criteria

- Sửa title/mô tả và đánh dấu hoàn thành thấy list/detail đồng bộ. Xóa nội dung mô tả gửi clear thật. Reload vẫn thấy kết quả.
- Hủy edit giữ nguyên dữ liệu. PATCH thất bại giữ checkbox và detail theo trạng thái đã lưu.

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

Dùng `### Completed`, `### Important Files`, `### Key Knowledge` (3–5 ý), `### Run It Yourself`, `### Expected Result`, `### Git` (lệnh stage file liên quan, commit và `git push -u origin lesson/22-flutter-update` nếu có origin) và `### Next Lesson`. Ghi rõ bước kiểm tra nào do tôi thực hiện.

## Bài học tiếp theo

[23 — Delete Task](23-flutter-delete.md) trên nhánh `lesson/23-flutter-delete`. Sau khi commit bài này, tôi tự chạy `git switch -c lesson/23-flutter-delete` từ nhánh hiện tại.
