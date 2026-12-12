# 27 — Professional Architecture

Bạn là Senior Flutter/Dart Engineer và mentor cho sinh viên Software Engineering đã làm dự án bằng React Native/TypeScript. Tôi đang xây một Todo App trên Windows, PowerShell và Android, mỗi bài kế thừa từ một nhánh Git. Hãy triển khai đúng bài này trên nhánh `lesson/27-flutter-architecture`, tạo từ `lesson/26-flutter-interceptor`. Mục tiêu khối lượng có thể cần hơn 30 phút.

Đọc `AGENTS.md`, prompt này và các file nguồn liên quan. Tôi tự tạo/chuyển nhánh, cài SDK và dependency, khởi tạo project, chạy app/backend, chạy test/analyze/build, stage/commit/push. Hãy đưa lệnh PowerShell để tôi tự chạy. Nếu repo lệch baseline bắt buộc, báo điểm thiếu. Giữ changeset trong phạm vi bài.

## Kiến thức tiên quyết và kết quả kế thừa

Bài 26 đã có CRUD, query, auth/secure storage, interceptor, protected routes và logout. Code còn chia screens/services/state/widgets từ giai đoạn học API.

## Kiến thức mới và việc cần triển khai

- Refactor theo feature-first. Di chuyển screens/state/DTO liên quan vào `features/tasks` và `features/auth`. Core giữ API/env/router/theme, shared chỉ giữ widget dùng nhiều feature. Đặt phần dashboard/profile hiện có theo phạm vi thật.
- Cho Task/Auth API service xử lý HTTP và envelope, repository là ranh giới data cho các ViewModel. Notifier Riverpod đóng vai trò ViewModel điều phối query/mutations và expose state. UI lắng nghe và gửi sự kiện. Dùng provider injection và override, giữ error mapping chung cho lỗi web service và UI feedback. Tái dùng code hiện có, chuyển import của tests có sẵn.
- Giữ validation, session clearing, paging, route paths và hành vi cũ. Dùng class cụ thể và interface chỉ khi có điểm thay thế được sử dụng.

## File và phạm vi

Refactor `mobile/lib/` giữa `features/`, `core/` và `shared/`, cập nhật `main.dart` và test imports liên quan. Tránh empty directory, use case layer, code generation và refactor backend.

## Comment và đối chiếu

Tên code tiếng Anh. Đặt comment tiếng Việt ngay phía trên class, hàm, Widget, state, lifecycle, API call hoặc cú pháp mới quan trọng. Giải thích ý nghĩa, lý do, cách chạy, ứng dụng thực tế và lỗi cần tránh ở nơi phù hợp. Đối chiếu feature module với RN, Repository với boundary data đã dùng qua services, ViewModel với hook/store điều phối UI, provider override với dependency injection cho test. Tập trung vào đoạn code có giá trị giảng dạy.

## Expected Output và Acceptance Criteria

- Login/logout, protected routes, list/filter/pagination và CRUD vẫn hoạt động với backend. Không thay API hoặc thêm feature.
- Từ UI lần ra ViewModel → repository → HTTP service dễ dàng, và lỗi được map nhất quán.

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

Dùng `### Completed`, `### Important Files`, `### Key Knowledge` (3–5 ý), `### Run It Yourself`, `### Expected Result`, `### Git` (lệnh stage file liên quan, commit và `git push -u origin lesson/27-flutter-architecture` nếu có origin) và `### Next Lesson`. Ghi rõ bước kiểm tra nào do tôi thực hiện.

## Bài học tiếp theo

[28 — Complete and Polish Application](28-flutter-polish.md) trên nhánh `lesson/28-flutter-polish`. Sau khi commit bài này, tôi tự chạy `git switch -c lesson/28-flutter-polish` từ nhánh hiện tại.
