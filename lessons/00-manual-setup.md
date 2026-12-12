# 00 — Manual Setup trên Windows

Làm các bước dưới đây trong PowerShell của Orca. Ví dụ dùng repo `D:\Projects\todart` (tên dự án Flutter Mastery), Flutter SDK tại `D:\SDKs\flutter` và Android SDK tại `D:\SDKs\Android`. Giữ SDK ngoài repo. Nếu SDK Android đã hoạt động ở vị trí khác, có thể dùng lại.

## 1. Git, Flutter SDK và Dart

1. Cài Git for Windows nếu thiếu. Kiểm tra bằng `git --version`.
2. Tải Flutter SDK bản Stable cho Windows. Giải nén vào `D:\SDKs` để có `D:\SDKs\flutter\bin\flutter.bat`.
3. Mở **Edit environment variables for your account** → **Path** của user → **New**. Thêm `D:\SDKs\flutter\bin`. Dart SDK được tích hợp trong Flutter SDK và cùng thư mục `bin` đã cung cấp lệnh `dart`.
4. Đóng và mở lại Orca cùng terminal để nhận PATH mới. Nếu có nhiều SDK, kiểm tra lệnh đang trỏ về Flutter SDK vừa chọn.

~~~powershell
git --version
Get-Command flutter, dart | Select-Object Name, Source
flutter --version
dart --version
flutter doctor -v
~~~

Tài liệu [cài Flutter thủ công](https://docs.flutter.dev/install/manual), [cấu hình PATH](https://docs.flutter.dev/install/add-to-path) và [Git for Windows](https://git-scm.com/download/win).

## 2. Android SDK và thiết bị

1. Cài Android Studio, mở **SDK Manager** và chọn **Android SDK Location**. Cài Android SDK Platform theo mục **Target Android** của Flutter, Build-Tools, Command-line Tools (latest) và Platform-Tools. Cài CMake và NDK (Side by side) theo mục thiết lập Android của Flutter. Nếu dùng máy ảo, cài thêm Android Emulator và system image phù hợp kiến trúc máy. Dùng JDK tích hợp của Android Studio nếu Flutter doctor nhận được.
2. Thêm `D:\SDKs\Android\platform-tools` vào user PATH nếu muốn chạy `adb` trực tiếp. Mở lại terminal. Nếu dùng đường dẫn SDK khác, nhập đường dẫn đó trong lệnh cấu hình dưới đây.
3. Đọc và chấp nhận Android SDK licenses. Trong kết quả doctor, tập trung vào **Flutter** và **Android toolchain**.

~~~powershell
flutter config --android-sdk 'D:\SDKs\Android'
flutter doctor --android-licenses
flutter doctor -v
~~~

- **Emulator.** Mở **Device Manager**, tạo Android Virtual Device và bấm Start. Nếu emulator báo lỗi tăng tốc, kiểm tra virtualization và hướng dẫn hypervisor của Android Studio.
- **Điện thoại.** Bật Developer options và USB debugging. Cắm cáp có truyền dữ liệu, mở khóa máy và chấp nhận hộp thoại RSA. Cài OEM USB driver Windows nếu máy không được nhận. Nếu `adb devices` báo `unauthorized`, kiểm tra lại xác nhận trên điện thoại.

~~~powershell
adb devices
flutter emulators
flutter devices
~~~

Tài liệu [thiết lập Android cho Flutter](https://docs.flutter.dev/platform-integration/android/setup) và [Android Emulator](https://developer.android.com/studio/run/emulator).

## 3. Tạo Flutter project và chạy app mặc định

Tại root repo. Nếu đã có `mobile/pubspec.yaml`, dùng project hiện tại và bắt đầu từ `Set-Location mobile`. Mở thiết bị Android trước khi chạy. Nếu có nhiều thiết bị, Flutter có thể yêu cầu chọn hoặc bạn có thể lấy ID từ `flutter devices` rồi dùng `-d`.

~~~powershell
Set-Location 'D:\Projects\todart'
flutter create --platforms=android --project-name todo_app --org com.fluttermastery --no-pub mobile
Set-Location mobile
flutter pub get
flutter run
~~~

Bấm nút cộng để xem ứng dụng counter mặc định đổi số, rồi gõ `q` trong terminal chạy Flutter để thoát. Lần chạy đầu sẽ tải các thành phần cần cho Android build.

Tài liệu [Flutter CLI](https://docs.flutter.dev/reference/flutter-cli).

## 4. Khởi tạo Node.js project

Cài một bản Node.js 24 LTS mới nhất trong nhánh 24.x. Bài 16 tận dụng `node:sqlite` đi kèm Node để lưu SQLite mà không cần cài SQLite driver native. Ở bước này chỉ chạy `npm.cmd init -y` để có manifest. `npm.cmd` dùng được trong PowerShell khi execution policy chặn `npm.ps1`.

~~~powershell
Set-Location 'D:\Projects\todart'
node --version
npm.cmd --version
New-Item -ItemType Directory -Path backend -Force | Out-Null
Set-Location backend
npm.cmd init -y
Set-Location ..
~~~

Tài liệu [tải Node.js](https://nodejs.org/en/download) và [node:sqlite](https://nodejs.org/api/sqlite.html).

## 5. Kiểm tra và commit vào main

~~~powershell
Set-Location 'D:\Projects\todart'
Get-Item README.md, AGENTS.md, ROADMAP.md, lessons, mobile\pubspec.yaml, mobile\android, backend\package.json
git branch --show-current
git branch --list main
~~~

- Nếu đang đứng ở nhánh khởi tạo tên `master` và chưa có `main`, chạy `git branch -m main`. Nếu đã có `main`, bảo đảm đang đứng đúng nhánh trước khi commit. Có thể dùng `git switch main` nếu Git cho phép giữ các thay đổi đang có.
- Kiểm tra danh sách file đã stage và giữ SDK, build output, cấu hình local, mật khẩu và keystore ngoài Git. Flutter đã sinh `mobile/.gitignore`. `exercises/dart/` sẽ xuất hiện từ bài 01.

~~~powershell
git add -- README.md AGENTS.md ROADMAP.md lessons mobile backend/package.json
git diff --cached --name-only
git commit -m "Set up Flutter Android and Node.js projects"
git remote -v
~~~

Nếu đã kết nối đúng `origin`, chạy `git push -u origin main`. Nếu chưa có `origin`, có thể dùng `git remote add origin (Read-Host 'URL cua remote repo')` trước. Nếu remote đã có lịch sử khác, kiểm tra lịch sử trước khi push.

## 6. Bắt đầu Lesson 01

Khi `main` đã có commit setup, tự tạo nhánh đầu tiên.

~~~powershell
git switch -c lesson/01-dart-variables
~~~

Mở [01 — Variables and Data Types](01-dart-variables.md), sao chép toàn bộ prompt vào session AI mới trong Orca rồi đọc code mà agent viết.
