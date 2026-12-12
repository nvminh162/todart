# 23 — Delete Task

Bạn là Senior Flutter/Dart Engineer và mentor cho sinh viên Software Engineering đã làm dự án bằng React Native/TypeScript. Tôi đang xây một Todo App trên Windows, PowerShell và Android, mỗi bài kế thừa từ một nhánh Git. Hãy triển khai đúng bài này trên nhánh `lesson/23-flutter-delete`, tạo từ `lesson/22-flutter-update`. Mục tiêu khối lượng 15–30 phút.

Đọc `AGENTS.md`, prompt này và các file nguồn liên quan. Tôi tự tạo/chuyển nhánh, cài SDK và dependency, khởi tạo project, chạy app/backend, chạy test/analyze/build, stage/commit/push. Hãy đưa lệnh PowerShell để tôi tự chạy. Nếu repo lệch baseline bắt buộc, báo điểm thiếu. Giữ changeset trong phạm vi bài.

## Kiến thức tiên quyết và kết quả kế thừa

Bài 22 đã tạo, sửa và hoàn thành task bằng API thật. List/detail có state nhất quán sau mutation. `DELETE /tasks/:id` trả `{data:null}` khi thành công.

## Kiến thức mới và việc cần triển khai

- Thêm nút xóa ở task detail, `showDialog<bool>` có hủy/xác nhận. Chỉ gọi `TaskApi.deleteTask(id)` khi true, khóa lần gọi đồng thời, cho feedback trên lỗi.
- Sau thành công invalidate danh sách và điều hướng về Tasks bằng ngữ cảnh còn tồn tại, kể cả khi chi tiết mở trực tiếp và không có screen trước để pop. Loại item khỏi list qua dữ liệu server, giữ item khi lỗi.

## File và phạm vi

Sửa TaskApi, detail screen và provider/điều hướng liên quan. Dùng lại button, dialog style và error UI hiện tại.

## Comment và đối chiếu

Tên code tiếng Anh. Đặt comment tiếng Việt ngay phía trên class, hàm, Widget, state, lifecycle, API call hoặc cú pháp mới quan trọng. Giải thích ý nghĩa, lý do, cách chạy, ứng dụng thực tế và lỗi cần tránh ở nơi phù hợp. Đối chiếu confirmation dialog với RN Alert, typed Future của dialog với callback xác nhận và deletion mutation với TanStack Query. Tập trung vào đoạn code có giá trị giảng dạy.

## Expected Output và Acceptance Criteria

- Hủy dialog không gửi DELETE. Xác nhận xóa đúng task, quay về list, GET detail cũ trả 404, reload không phục hồi task.
- Lỗi server vẫn cho thử lại và không rời màn hình với trạng thái xóa thành công giả.

## Lệnh để tôi tự chạy

Giữ server bài 16 đang chạy trong terminal riêng (`npm.cmd start` từ `backend/`). Trên máy Windows mở `http://localhost:3000/docs`, gọi `POST /auth/login` bằng tài khoản demo rồi lấy `data.accessToken`. Khối sau dùng Android Emulator. Khi dùng điện thoại, có thể chạy `adb reverse tcp:3000 tcp:3000` và thay origin thành `http://127.0.0.1:3000`, hoặc dùng IP LAN của Windows nếu server lắng nghe trên LAN. Giữ hậu tố `/api/v1`.

~~~powershell
Set-Location 'D:\Projects\todart\mobile'
$demoToken = Read-Host 'Dan access token demo'
try {
  flutter run --dart-define=API_BASE_URL=http://10.0.2.2:3000/api/v1 "--dart-define=DEMO_ACCESS_TOKEN=$demoToken"
} finally {
  Remove-Variable demoToken -ErrorAction SilentlyContinue
}
~~~

Token này dùng cho phiên debug local. Giữ token khỏi source, cấu hình được commit và APK chia sẻ.

## Phản hồi sau khi viết code

Dùng `### Completed`, `### Important Files`, `### Key Knowledge` (3–5 ý), `### Run It Yourself`, `### Expected Result`, `### Git` (lệnh stage file liên quan, commit và `git push -u origin lesson/23-flutter-delete` nếu có origin) và `### Next Lesson`. Ghi rõ bước kiểm tra nào do tôi thực hiện.

## Bài học tiếp theo

[24 — Search, Filter and Pagination](24-flutter-query.md) trên nhánh `lesson/24-flutter-query`. Sau khi commit bài này, tôi tự chạy `git switch -c lesson/24-flutter-query` từ nhánh hiện tại.
