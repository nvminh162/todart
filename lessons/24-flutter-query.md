# 24 — Search, Filter and Pagination

Bạn là Senior Flutter/Dart Engineer và mentor cho sinh viên Software Engineering đã làm dự án bằng React Native/TypeScript. Tôi đang xây một Todo App trên Windows, PowerShell và Android, mỗi bài kế thừa từ một nhánh Git. Hãy triển khai đúng bài này trên nhánh `lesson/24-flutter-query`, tạo từ `lesson/23-flutter-delete`. Mục tiêu khối lượng 15–30 phút.

Đọc `AGENTS.md`, prompt này và các file nguồn liên quan. Tôi tự tạo/chuyển nhánh, cài SDK và dependency, khởi tạo project, chạy app/backend, chạy test/analyze/build, stage/commit/push. Hãy đưa lệnh PowerShell để tôi tự chạy. Nếu repo lệch baseline bắt buộc, báo điểm thiếu. Giữ changeset trong phạm vi bài.

## Kiến thức tiên quyết và kết quả kế thừa

Bài 23 đã có CRUD task trên SQLite, Riverpod chịu trách nhiệm list. Backend có `search,status,priority,categoryId,sortBy,sortOrder,page,limit` và trả `pagination:{page,limit,total,totalPages}`.

## Kiến thức mới và việc cần triển khai

- Tạo state query (`Notifier`) chứa search, status, priority, categoryId, sortBy/sortOrder. Dùng debounce ngắn cho text, dispose timer/controller, gửi filter qua `queryParameters` và reset trang khi query đổi. Bỏ filter client tạm thời từ bài 20. Dùng GET categories để lấy lựa chọn filter.
- Đổi TaskApi trả kết quả có items và pagination. Giữ AsyncNotifier chịu trách nhiệm trang đầu và load more. Dùng ScrollController hoặc threshold tương đương, chặn request trùng, dừng khi hết trang và giữ item đã tải khi append lỗi. Loại trùng bằng id nếu dữ liệu dịch trang sau mutation. Bỏ qua hoặc cancel response thuộc query/session cũ. Refresh/mutation reset page theo query hiện tại.
- Thêm control search, filter, sorting và loading/Retry nhỏ cuối list. Thử seed với `limit=10` để có nhiều trang.

## File và phạm vi

Sửa `mobile/lib/services/task_api.dart`, `mobile/lib/state/task_providers.dart`, TaskListScreen và widgets tìm kiếm/lọc liên quan. Có thể thêm CategoryApi đọc categories. Dùng DTO query/page trong file riêng nếu giúp source dễ đọc. Giữ backend contract cố định.

## Comment và đối chiếu

Tên code tiếng Anh. Đặt comment tiếng Việt ngay phía trên class, hàm, Widget, state, lifecycle, API call hoặc cú pháp mới quan trọng. Giải thích ý nghĩa, lý do, cách chạy, ứng dụng thực tế và lỗi cần tránh ở nơi phù hợp. Đối chiếu debounce, query key và infinite scroll với `useInfiniteQuery`. Giải thích stale response và reset pagination khi input thay đổi. Tập trung vào đoạn code có giá trị giảng dạy.

## Expected Output và Acceptance Criteria

- Search theo title/description, đổi status/priority/category và sort trên server. Gõ nhanh rồi đổi filter không đè kết quả mới bằng response cũ.
- Cuộn tải trang thêm một lần mỗi trang, có retry cho append, hết trang dừng. Sau create/edit/delete hay pull-to-refresh, list phản ánh đúng query và không trùng ID.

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

Dùng `### Completed`, `### Important Files`, `### Key Knowledge` (3–5 ý), `### Run It Yourself`, `### Expected Result`, `### Git` (lệnh stage file liên quan, commit và `git push -u origin lesson/24-flutter-query` nếu có origin) và `### Next Lesson`. Ghi rõ bước kiểm tra nào do tôi thực hiện.

## Bài học tiếp theo

[25 — Authentication](25-flutter-auth.md) trên nhánh `lesson/25-flutter-auth`. Sau khi commit bài này, tôi tự chạy `git switch -c lesson/25-flutter-auth` từ nhánh hiện tại.
