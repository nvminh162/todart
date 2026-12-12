# 19 — Async UI States

Bạn là Senior Flutter/Dart Engineer và mentor cho sinh viên Software Engineering đã làm dự án bằng React Native/TypeScript. Tôi đang xây một Todo App trên Windows, PowerShell và Android, mỗi bài kế thừa từ một nhánh Git. Hãy triển khai đúng bài này trên nhánh `lesson/19-flutter-async-ui`, tạo từ `lesson/18-flutter-fetch`. Mục tiêu khối lượng 15–30 phút.

Đọc `AGENTS.md`, prompt này và các file nguồn liên quan. Tôi tự tạo/chuyển nhánh, cài SDK và dependency, khởi tạo project, chạy app/backend, chạy test/analyze/build, stage/commit/push. Hãy đưa lệnh PowerShell để tôi tự chạy. Nếu repo lệch baseline bắt buộc, báo điểm thiếu. Giữ changeset trong phạm vi bài.

## Kiến thức tiên quyết và kết quả kế thừa

Bài 18 đã có FutureBuilder với Future được cache và TaskApi đọc list/detail thật. Backend dùng JWT demo và trạng thái lỗi HTTP.

## Kiến thức mới và việc cần triển khai

- Hoàn thiện các trạng thái `loading`, `success`, `error`, `empty`. Dùng một hàm refresh cập nhật Future có chủ đích, Retry button và `RefreshIndicator` trên scrollable dùng cả khi danh sách rỗng. Duy trì dữ liệu cũ trong lúc refresh nếu cách hiện tại hỗ trợ gọn.
- Giải thích lỗi mạng/401 với hướng dẫn phù hợp cho local demo, giữ server detail không nhảy UI sai id. Tránh `setState` hoặc dùng context sau dispose. Lỗi refresh phải có giao diện xử lý và không để Future error rơi ra ngoài.

## File và phạm vi

Chỉ sửa TaskListScreen, detail screen và shared UI widgets tối thiểu để hiển thị loading/error/empty. Giữ Dio, TaskApi và model từ bài trước.

## Comment và đối chiếu

Tên code tiếng Anh. Đặt comment tiếng Việt ngay phía trên class, hàm, Widget, state, lifecycle, API call hoặc cú pháp mới quan trọng. Giải thích ý nghĩa, lý do, cách chạy, ứng dụng thực tế và lỗi cần tránh ở nơi phù hợp. Đối chiếu pull-to-refresh với RN RefreshControl, lifecycle safety với cleanup/cancellation và biểu diễn trạng thái explicit với UI query state. Tập trung vào đoạn code có giá trị giảng dạy.

## Expected Output và Acceptance Criteria

- Server bật hiện danh sách, server tắt hiện lỗi có Retry, token lỗi hiện hướng dẫn lấy lại token. Với tài khoản trống, có empty state và kéo refresh được.
- Vuốt refresh hoặc Retry tạo đúng lần tải theo thao tác. Rời màn hình khi đang tải không gây lỗi lifecycle.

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

Dùng `### Completed`, `### Important Files`, `### Key Knowledge` (3–5 ý), `### Run It Yourself`, `### Expected Result`, `### Git` (lệnh stage file liên quan, commit và `git push -u origin lesson/19-flutter-async-ui` nếu có origin) và `### Next Lesson`. Ghi rõ bước kiểm tra nào do tôi thực hiện.

## Bài học tiếp theo

[20 — Riverpod State Management](20-flutter-riverpod.md) trên nhánh `lesson/20-flutter-riverpod`. Sau khi commit bài này, tôi tự chạy `git switch -c lesson/20-flutter-riverpod` từ nhánh hiện tại.
