# 30 — Final Release

Bạn là Senior Flutter/Dart Engineer và mentor cho sinh viên Software Engineering đã làm dự án bằng React Native/TypeScript. Tôi đang xây một Todo App trên Windows, PowerShell và Android, mỗi bài kế thừa từ một nhánh Git. Hãy triển khai đúng bài này trên nhánh `lesson/30-flutter-release`, tạo từ `lesson/29-flutter-testing`. Mục tiêu khối lượng có thể cần hơn 30 phút.

Đọc `AGENTS.md`, prompt này và các file nguồn liên quan. Tôi tự tạo/chuyển nhánh, cài SDK và dependency, khởi tạo project, chạy app/backend, chạy test/analyze/build, stage/commit/push. Hãy đưa lệnh PowerShell để tôi tự chạy. Nếu repo lệch baseline bắt buộc, báo điểm thiếu. Giữ changeset trong phạm vi bài.

## Kiến thức tiên quyết và kết quả kế thừa

Bài 29 đã có Todo App hoàn chỉnh với REST/SQLite, auth, categories, dashboard, profile, test và hướng dẫn debug. Tôi có Android SDK và tự chạy analyzer, build, cài app.

## Kiến thức mới và việc cần triển khai

- Review các luồng chính trước release và chỉnh tên hiển thị Android thành `Flutter Mastery Todo`, dùng icon launcher gốc theo nghiệp vụ Todo (có thể dùng Android VectorDrawable để giảm asset/dependency ngoài). Bảo toàn application ID, đặt version name/code hợp lý dựa trên pubspec, kiểm tra INTERNET permission và bản release giữ cleartext bị chặn.
- Dùng `API_BASE_URL` qua dart-define. Giữ debug có thể trỏ local theo tài liệu. Release yêu cầu URL HTTPS rõ ràng kết thúc `/api/v1`, không mặc định localhost, loopback, địa chỉ emulator hoặc HTTP. Hiển thị lỗi cấu hình rõ thay vì gửi request sai. Backend HTTPS cần truy cập được từ Android, dùng SQLite trên thư mục persistent và cấu hình env production do tôi quản lý.
- Cấu hình signing Gradle tương ứng Kotlin DSL/Groovy hiện tại. Đọc thông tin release keystore từ file local được ignore, cung cấp file mẫu hoặc hướng dẫn tên key. Debug vẫn dùng được khi thiếu keystore. APK dùng để cài trực tiếp, AAB để phân phối qua Google Play, debug dùng dev tooling và release là bản tối ưu hóa có chữ ký release. Giữ secret JWT/keystore ngoài dart-define và Git.
- Trình bày checklist smoke test APK gồm cài trên Android, mở app, đăng nhập và CRUD qua HTTPS, mở lại kiểm tra session, kiểm tra dữ liệu SQLite còn sau restart backend. Tôi tự cấu hình endpoint thực, tạo keystore, chạy lệnh build và cài APK.

## File và phạm vi

Sửa `mobile/lib/` ở cấu hình env và chỗ dùng tên app, `mobile/android/app/src/main/AndroidManifest.xml`, Android launcher resources, Gradle signing/ignore và `mobile/pubspec.yaml` nếu cần. Thêm hướng dẫn release gần `mobile/` khi cần lưu các bước ký. Phạm vi server và Play Store do tôi quản lý.

## Comment và đối chiếu

Tên code tiếng Anh. Đặt comment tiếng Việt ngay phía trên class, hàm, Widget, state, lifecycle, API call hoặc cú pháp mới quan trọng. Giải thích ý nghĩa, lý do, cách chạy, ứng dụng thực tế và lỗi cần tránh ở nơi phù hợp. Đối chiếu dart-define với cấu hình build của React Native và application ID/Gradle signing với Android native trong RN. Phân biệt biến cấu hình client công khai với secret backend. Tập trung vào đoạn code có giá trị giảng dạy.

## Expected Output và Acceptance Criteria

- Debug vẫn chạy local. Thiếu/nhập sai API URL release hiện lỗi rõ, release truyền URL HTTPS thật có thể gọi health/login/tasks từ thiết bị.
- App có tên và icon đúng, config signing tham chiếu keystore local được ignore, lệnh APK/AAB đúng và hướng dẫn vị trí APK. Tình trạng cài APK chỉ được xác nhận sau khi tôi tự build và thử.

## Lệnh để tôi tự chạy

Trước khi build, tự chạy backend qua endpoint HTTPS công khai hoặc nội bộ mà Android kiểm tra được chứng chỉ. Xác nhận health từ máy phát triển và từ mạng của thiết bị. Dùng production secret và database persistence trên server. Seed demo dành cho môi trường học. Có thể cài APK lên Galaxy qua [kết nối RDB](00-manual-setup.md#kết-nối-galaxy-s24-qua-rdb). Bản release gọi API HTTPS trực tiếp từ thiết bị.

Nếu chưa có release keystore, tôi tự mở PowerShell và chạy `keytool` từ JDK. Nếu lệnh không có trong PATH, dùng `keytool.exe` trong thư mục `bin` của JDK mà `flutter doctor -v` liệt kê. Giữ file ở ngoài repo, chọn mật khẩu tại prompt và lưu bản sao riêng.

~~~powershell
$todartKeyPath = Join-Path $env:USERPROFILE 'todart-release.jks'
keytool -genkeypair -v -keystore $todartKeyPath -storetype JKS -keyalg RSA -keysize 2048 -validity 10000 -alias todo-release
~~~

Tạo `mobile/android/key.properties` theo Gradle đã chỉnh với `storeFile`, `storePassword`, `keyAlias` và `keyPassword`. Dùng đường dẫn tuyệt đối với dấu slash xuôi ở Windows, hoặc dạng được escape cho Java properties. Dùng cùng key để ký các bản cập nhật của app.

~~~powershell
Set-Location 'D:\Projects\todart\mobile'
$todoApiUrl = (Read-Host 'Nhap URL HTTPS cua API, ket thuc bang /api/v1').TrimEnd('/')
$todoUri = [uri]$todoApiUrl
if (-not $todoUri.IsAbsoluteUri -or $todoUri.Scheme -ne 'https' -or $todoUri.AbsolutePath -ne '/api/v1') {
  throw 'Can URL HTTPS tuyet doi co path /api/v1'
}
Invoke-RestMethod "$todoApiUrl/health"
flutter analyze
flutter test
flutter build apk --release "--dart-define=API_BASE_URL=$todoApiUrl"
adb devices -l
$androidDeviceId = Read-Host 'Dan dung ID Galaxy tu danh sach'
adb -s $androidDeviceId install -r '.\build\app\outputs\flutter-apk\app-release.apk'
~~~

Nếu cần AAB cho Play, dùng `flutter build appbundle --release "--dart-define=API_BASE_URL=$todoApiUrl"`. Với thiết bị đang cài debug dùng cùng application ID nhưng chữ ký khác, thử APK trên một thiết bị chưa có bản debug để kiểm tra cài đặt. Hoàn tất smoke test HTTPS/auth/CRUD/session ngay trên thiết bị. Tài liệu [build, ký và phát hành Android](https://docs.flutter.dev/deployment/android).


## Phản hồi sau khi viết code

Dùng `### Completed`, `### Important Files`, `### Key Knowledge` (3–5 ý), `### Run It Yourself`, `### Expected Result`, `### Git` (lệnh stage file liên quan, commit và `git push -u origin lesson/30-flutter-release` nếu có origin) và `### Next Lesson`. Ghi rõ bước kiểm tra nào do tôi thực hiện.

## Bài học tiếp theo

Bài 30 kết thúc chuỗi. Sau khi tự kiểm tra APK, tôi commit cấu hình release trên nhánh hiện tại.
