# 18 — Fetch Real API

Bạn là Senior Flutter/Dart Engineer và mentor cho sinh viên Software Engineering đã làm dự án bằng React Native/TypeScript. Tôi đang xây một Todo App trên Windows, PowerShell và Android, mỗi bài kế thừa từ một nhánh Git. Hãy triển khai đúng bài này trên nhánh `lesson/18-flutter-fetch`, tạo từ `lesson/17-flutter-dio`. Mục tiêu khối lượng 15–30 phút.

Đọc `AGENTS.md`, prompt này và các file nguồn liên quan. Tôi tự tạo/chuyển nhánh, cài SDK và dependency, khởi tạo project, chạy app/backend, chạy test/analyze/build, stage/commit/push. Hãy đưa lệnh PowerShell để tôi tự chạy. Nếu repo lệch baseline bắt buộc, báo điểm thiếu. Giữ changeset trong phạm vi bài.

## Kiến thức tiên quyết và kết quả kế thừa

Bài 17 đã có Dio client, API_BASE_URL, manual bearer và health debug. `/api/v1/tasks` trả `{data:[...],pagination:{...}}`, `/api/v1/tasks/:id` trả `{data:Task}`. Bài 07/08 đã có Task.fromJson.

## Kiến thức mới và việc cần triển khai

- Thêm `TaskApi` có `getTasks()` và `getTask(id)`, dùng client hiện tại và map JSON envelope vào model. Kiểm tra shape trước parse để lỗi phản ánh dữ liệu sai.
- Đổi list sang API thật bằng `FutureBuilder<List<Task>>` và Future được giữ từ `initState`, không gọi mới từ mỗi `build`. Route chi tiết dùng ID để fetch task, đổi Future khi id đổi. Có thể xóa nút smoke health khỏi Dashboard khi list đã chứng minh kết nối.
- Chỉ giữ tool đọc dữ liệu. Luồng tạo/toggle local khi chưa thể ghi server cần vô hiệu hóa ở màn hình API hoặc hiển thị rõ chưa lưu, để bài 21/22 nối lại feature. Giữ route và form để dùng lại. Bài này chỉ tải trang mặc định đầu tiên.

## File và phạm vi

Tạo `mobile/lib/services/task_api.dart`, chỉnh TaskListScreen, task detail và chỗ wiring trong `app_router.dart`/`main.dart` liên quan đến dữ liệu cũ. Bỏ fixture khỏi luồng đọc task và giữ fixture ở màn còn dùng.

## Comment và đối chiếu

Tên code tiếng Anh. Đặt comment tiếng Việt ngay phía trên class, hàm, Widget, state, lifecycle, API call hoặc cú pháp mới quan trọng. Giải thích ý nghĩa, lý do, cách chạy, ứng dụng thực tế và lỗi cần tránh ở nơi phù hợp. Đối chiếu Future và FutureBuilder với Promise + loading state trong RN. Giải thích vì sao tạo future trong render/build có thể lặp request. Tập trung vào đoạn code có giá trị giảng dạy.

## Expected Output và Acceptance Criteria

- Danh sách hiển thị trang đầu dữ liệu demo seed và detail tải task theo ID từ server.
- Đổi dữ liệu qua Swagger rồi mở lại app/thành phần sẽ đọc dữ liệu mới. Rebuild theme không tạo request cùng id liên tục. Token sai cho lỗi dễ nhận.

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

Dùng `### Completed`, `### Important Files`, `### Key Knowledge` (3–5 ý), `### Run It Yourself`, `### Expected Result`, `### Git` (lệnh stage file liên quan, commit và `git push -u origin lesson/18-flutter-fetch` nếu có origin) và `### Next Lesson`. Ghi rõ bước kiểm tra nào do tôi thực hiện.

## Bài học tiếp theo

[19 — Async UI States](19-flutter-async-ui.md) trên nhánh `lesson/19-flutter-async-ui`. Sau khi commit bài này, tôi tự chạy `git switch -c lesson/19-flutter-async-ui` từ nhánh hiện tại.
