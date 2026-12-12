# 29 — Testing and Debugging

Bạn là Senior Flutter/Dart Engineer và mentor cho sinh viên Software Engineering đã làm dự án bằng React Native/TypeScript. Tôi đang xây một Todo App trên Windows, PowerShell và Android, mỗi bài kế thừa từ một nhánh Git. Hãy triển khai đúng bài này trên nhánh `lesson/29-flutter-testing`, tạo từ `lesson/28-flutter-polish`. Mục tiêu khối lượng 15–30 phút.

Đọc `AGENTS.md`, prompt này và các file nguồn liên quan. Tôi tự tạo/chuyển nhánh, cài SDK và dependency, khởi tạo project, chạy app/backend, chạy test/analyze/build, stage/commit/push. Hãy đưa lệnh PowerShell để tôi tự chạy. Nếu repo lệch baseline bắt buộc, báo điểm thiếu. Giữ changeset trong phạm vi bài.

## Kiến thức tiên quyết và kết quả kế thừa

Bài 28 hoàn tất các feature. Kiến trúc repository/provider có thể override cho test. Có Android app & REST API chạy từ các bài trước.

## Kiến thức mới và việc cần triển khai

- Viết unit test cho mapping Task với nullable, enum/ISO date và một ViewModel có logic quan trọng như bỏ response pagination đã cũ hoặc invalidation phiên. Dùng fake repository/provider override, kiểm soát Future bằng Completer nếu cần. Thêm widget test cho ít nhất một luồng quan trọng như validation form hoặc error → retry → list, giữ smoke test tương thích. Không gọi backend/secure storage thật từ test.
- Cung cấp bước mở Flutter DevTools từ terminal/IDE, đặt breakpoint ở repository và AsyncNotifier, xem Inspector/Debugger, kiểm tra request an toàn không lộ access token. Giải thích cách đọc `RenderFlex overflow`, setState after dispose, timeout/DioException và `flutter analyze`.

## File và phạm vi

Tạo unit/widget tests dưới `mobile/test/` và điều chỉnh smoke test. Chỉ sửa production code để khắc phục lỗi cụ thể hoặc tận dụng dependency injection đã có. Dùng `flutter_test` và fake đơn giản trước khi thêm dependency.

## Comment và đối chiếu

Tên code tiếng Anh. Đặt comment tiếng Việt ngay phía trên class, hàm, Widget, state, lifecycle, API call hoặc cú pháp mới quan trọng. Giải thích ý nghĩa, lý do, cách chạy, ứng dụng thực tế và lỗi cần tránh ở nơi phù hợp. Đối chiếu unit/widget test với Jest và React Native Testing Library, fake repository/provider override với mock injection, `pump` với bước xử lý frame và async. Tập trung vào đoạn code có giá trị giảng dạy.

## Expected Output và Acceptance Criteria

- Test tập trung assert kết quả có thể quan sát, dùng fixtures/fakes, không yêu cầu mạng hoặc Android emulator để chạy flutter test.
- Phản hồi chỉ rõ breakpoint, dữ liệu cần quan sát và cách tái hiện một lỗi. Tôi tự chạy analyze, test và DevTools.

## Lệnh để tôi tự chạy

Backend chỉ cần khi chạy app smoke/DevTools. Các test dùng fake để chạy độc lập. Khi chạy app, giữ Galaxy kết nối RDB theo [setup Android](00-manual-setup.md#kết-nối-galaxy-s24-qua-rdb) và backend bài 16 đang chạy.

~~~powershell
Set-Location 'D:\Projects\todart\mobile'
flutter analyze
flutter test
adb devices -l
$androidDeviceId = Read-Host 'Dan dung ID Galaxy tu danh sach'
adb -s $androidDeviceId reverse tcp:3000 tcp:3000
if ($LASTEXITCODE -ne 0) { throw 'Kiem tra ket noi RDB va ID Galaxy, roi chay lai.' }
flutter run -d $androidDeviceId --dart-define=API_BASE_URL=http://127.0.0.1:3000/api/v1
~~~

Mở link DevTools khi `flutter run` hiển thị hoặc dùng lệnh mở DevTools trong IDE. Dùng debugger để đặt breakpoint, Inspector để xem constraints của task row và Network để đối chiếu method/status. Tài liệu [Flutter DevTools](https://docs.flutter.dev/tools/devtools).

## Phản hồi sau khi viết code

Dùng `### Completed`, `### Important Files`, `### Key Knowledge` (3–5 ý), `### Run It Yourself`, `### Expected Result`, `### Git` (lệnh stage file liên quan, commit và `git push -u origin lesson/29-flutter-testing` nếu có origin) và `### Next Lesson`. Ghi rõ bước kiểm tra nào do tôi thực hiện.

## Bài học tiếp theo

[30 — Final Release](30-flutter-release.md) trên nhánh `lesson/30-flutter-release`. Sau khi commit bài này, tôi tự chạy `git switch -c lesson/30-flutter-release` từ nhánh hiện tại.
