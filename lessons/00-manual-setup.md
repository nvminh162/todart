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

## 2. Android SDK và Samsung Remote Test Lab

1. Cài Android Studio, mở **SDK Manager** và chọn **Android SDK Location**. Cài Android SDK Platform theo mục **Target Android** của Flutter, Build-Tools, Command-line Tools (latest) và Platform-Tools. Cài CMake và NDK (Side by side) theo mục thiết lập Android của Flutter. Nếu dùng máy ảo, cài thêm Android Emulator và system image phù hợp kiến trúc máy. Dùng JDK tích hợp của Android Studio nếu Flutter doctor nhận được.
2. Thêm thư mục chứa `adb.exe`, ví dụ `D:\SDKs\Android\platform-tools`, vào **Path** của user để cả PowerShell và `rdb.exe` tìm được ADB. Nếu dùng lại SDK của HomeSpace, lấy **Android SDK Location** hiện tại trong SDK Manager. Mở lại Orca, terminal và cửa sổ RDB sau khi sửa PATH.
3. Đọc và chấp nhận Android SDK licenses. Trong kết quả doctor, tập trung vào **Flutter** và **Android toolchain**.

~~~powershell
flutter config --android-sdk 'D:\SDKs\Android'
flutter doctor --android-licenses
flutter doctor -v
adb version
~~~

### Kết nối Galaxy S24+ qua RDB

1. Giữ phiên Galaxy đã đặt đang mở trong trình duyệt. Tải `rdb.zip` từ **Remote Debug Bridge → Download**, giải nén trên máy rồi chạy `rdb.exe` trong cửa sổ riêng.
2. Trong Web Client, chọn lại **Remote Debug Bridge → Connect**. Giữ màn hình Galaxy sáng và mở khóa, bấm **Allow** nếu hiện hộp thoại USB debugging. Giữ cửa sổ RDB và phiên trình duyệt mở khi sử dụng.
3. Kiểm tra thiết bị từ PowerShell. Nếu đã thấy Galaxy ở trạng thái `device`, dùng luôn serial ở cột đầu. Nếu chưa xuất hiện và RDB báo `RDB server listening on port:`, nhập **cổng của phiên hiện tại** theo bước bên dưới.

~~~powershell
adb devices -l
~~~

Chỉ chạy khối sau khi cần kết nối thủ công với cổng RDB.

~~~powershell
$rdbPort = Read-Host 'Nhap so cong RDB cua phien hien tai'
adb connect "localhost:$rdbPort"
adb devices -l
~~~

Khi đã thấy trạng thái `device`, kiểm tra ADB và Flutter cùng nhận Galaxy. Giữ biến `$androidDeviceId` trong PowerShell này để dùng khi chạy app. Dán đúng ID đang hiển thị, bao gồm `localhost:cổng` nếu ID có dạng đó.

~~~powershell
$androidDeviceId = Read-Host 'Dan ID Galaxy tu cot dau cua adb devices -l'
adb -s $androidDeviceId shell echo OK
flutter devices
~~~

- **`unauthorized`.** Mở khóa Galaxy và xác nhận hộp thoại USB debugging trong Web Client.
- **`offline` hoặc đổi phiên.** Kiểm tra RDB còn mở, kết nối lại từ Web Client và dùng cổng/ID mới nếu có. Với kết nối thủ công bị treo, dùng `adb disconnect` cho ID cũ rồi chạy lại `adb connect` với cổng hiện tại.
- **ADB CLI thấy Galaxy nhưng Flutter chưa thấy.** Kiểm tra `Get-Command adb` và SDK path trong `flutter doctor -v`. Sau khi chỉnh PATH hoặc SDK, mở terminal Orca mới và chạy lại `flutter devices`.

Tài liệu [thiết lập Android cho Flutter](https://docs.flutter.dev/platform-integration/android/setup), [hướng dẫn RDB của Samsung](https://developer.samsung.com/remote-test-lab/blog/en/2022/07/13/connect-to-devices-on-remote-test-lab-using-rdb-in-android-studio) và [luồng RDB từng dùng trong HomeSpace](https://github.com/homespace-platform/hs-mobile-app/blob/master/docs/huong-dan-chay-mobile.md#option-1--samsung-remote-test-lab).

Nếu cần dùng thiết bị khác, Android Studio **Device Manager** có thể mở Emulator. Với điện thoại cắm USB, bật USB debugging và xác nhận RSA. Chọn ID tương ứng từ `flutter devices`.

## 3. Tạo Flutter project và chạy app mặc định

Tại root repo. Nếu đã có `mobile/pubspec.yaml`, dùng project hiện tại và bắt đầu từ `Set-Location mobile`. Giữ Galaxy kết nối RDB và dùng `$androidDeviceId` của mục trên. Nếu chạy từ terminal mới, lấy lại ID từ `flutter devices`.

~~~powershell
Set-Location 'D:\Projects\todart'
flutter create --platforms=android --project-name todo_app --org com.fluttermastery --no-pub mobile
Set-Location mobile
flutter pub get
flutter run -d $androidDeviceId
~~~

Bấm nút cộng để xem ứng dụng counter mặc định đổi số, rồi gõ `q` trong terminal chạy Flutter để thoát. Lần chạy đầu sẽ tải các thành phần cần cho Android build.

Ở bài 08–15, dùng `flutter run -d $androidDeviceId` trong thư mục `mobile/` nếu muốn chọn thẳng Galaxy. Từ bài 17, chuyển tiếp thêm cổng backend với `adb reverse`. Xem [bài 17 — Dio and API Client](17-flutter-dio.md) để kiểm tra kết nối HTTP.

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
