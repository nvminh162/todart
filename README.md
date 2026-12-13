# Todart Mobile

Ứng dụng Flutter cho Android giúp bạn lên kế hoạch tuần, theo dõi từng bước và quản lý công việc trên bảng Kanban. Mobile và [Todart web](https://todart-alpha.vercel.app) dùng chung REST API của Next.js. Khi dùng cùng tài khoản và môi trường, bạn có thể tạo việc trên web rồi kéo làm mới trên Galaxy để xem.

[Lộ trình 30 bài](docs/todo.md) · [Kiểm tra trên Galaxy](docs/checklist.md) · [Ký APK](#khóa-ký-release)

## Tính năng

- **Tài khoản** — Đăng ký, đăng nhập bằng email hoặc Google, khôi phục phiên, sửa hồ sơ và đăng xuất.
- **Công việc** — Tạo, sửa, xóa, nhân bản, chia thành các bước, đặt hạn giờ, ưu tiên, danh mục và dấu sao.
- **Lập kế hoạch** — Tìm cả trong checklist, lọc theo trạng thái, xem lịch 7 ngày tới và kéo thả giữa các cột Kanban.
- **Tiến độ** — Xem việc quá hạn, thống kê hoàn thành trong 7 ngày qua và tiến độ từng danh mục. Ứng dụng ghi nhớ giao diện sáng/tối và chế độ danh sách/bảng.

## Chọn bước cần làm

| Bạn đang ở đâu? | Bắt đầu từ đây |
| --- | --- |
| Máy đã build được APK nhưng Android báo gói không hợp lệ | [Kiểm tra và thiết lập khóa ký](#khóa-ký-release) |
| Máy Windows mới | [Chuẩn bị máy build](#chuẩn-bị-máy-build), sau đó khôi phục khóa cũ |
| Máy đã ký được bản trước | [Build và kiểm tra APK](#build-và-kiểm-tra-apk) |
| Chỉ muốn cài trên điện thoại khác | [Cài trên Android](#cài-trên-android) |

## Chuẩn bị máy build

Chỉ làm một lần trên mỗi máy Windows. Repo chứa ứng dụng Flutter. Để build bản dùng API Vercel, bạn có thể bỏ qua Next.js local, RDB và bước kết nối điện thoại.

1. Cài Git, [Flutter SDK](https://docs.flutter.dev/install/manual) và [Android Studio](https://docs.flutter.dev/platform-integration/android/setup). Máy đã build Todart dùng Flutter 3.50.3, Dart 3.14.3. Kiểm tra ràng buộc Dart trong [pubspec.yaml](pubspec.yaml) nếu dùng Flutter khác.
2. Trong **SDK Manager**, cài Android SDK Platform 36, Build-Tools 36.0.0, Platform-Tools và Command-line Tools. Vào **SDK Tools → Show Package Details → NDK (Side by side)**, chọn `28.2.13676358` cho bản Flutter trên. Đổi điện thoại vẫn dùng cùng NDK.
3. Thêm `flutter\bin` và `platform-tools` vào PATH. Đặt `ANDROID_HOME` trỏ tới Android SDK và `JAVA_HOME` tới JDK có `bin\keytool.exe`. Ví dụ dưới đây dùng đường dẫn của máy hiện tại. Nếu máy mới dùng đường dẫn khác, sửa hai dòng đầu theo vị trí cài đặt thực tế.

```powershell
$env:ANDROID_HOME = 'D:\AppData\Android'
$env:JAVA_HOME = 'D:\AppData\Android\Android Studio\jbr'
flutter --version
dart --version
flutter doctor --android-licenses
flutter doctor -v
```

Kiểm tra mục Android toolchain trong `flutter doctor`. Khi clone lần đầu, dùng tài khoản có quyền truy cập repo. Bỏ qua lệnh clone nếu đã có mã nguồn.

```powershell
git clone https://github.com/nvminh162/todart.git 'D:\Projects\todart\mobile'
```

## Cấu hình môi trường

Chạy trong PowerShell. Các lệnh sao chép chỉ tạo file còn thiếu.

```powershell
Set-Location 'D:\Projects\todart\mobile'
flutter pub get
if (-not (Test-Path env/dev.json)) { Copy-Item env/example.json env/dev.json }
if (-not (Test-Path env/prod.json)) { Copy-Item env/example.json env/prod.json }
```

Mở từng file vừa tạo và đặt `API_BASE_URL` theo bảng. File mẫu dùng URL local nên cần đổi URL trong `prod.json` trước khi build.

| Mục đích | File | `API_BASE_URL` |
| --- | --- | --- |
| Chạy local | `env/dev.json` | `http://127.0.0.1:3000/api/v1` |
| Build APK release | `env/prod.json` | `https://todart-alpha.vercel.app/api/v1` |

Điền `GOOGLE_WEB_CLIENT_ID` bằng **Web Client ID** khớp với `GOOGLE_CLIENT_ID` của backend tương ứng. Khi đổi máy, có thể khôi phục hai file JSON từ máy cũ. Git chỉ theo dõi [file mẫu](env/example.json).

Giữ Google Client Secret, khóa JWT, URI MongoDB và mật khẩu ký ngoài hai file JSON. Các giá trị truyền bằng `--dart-define-from-file` có thể được đọc từ APK.

## Chạy local trên Galaxy

**Terminal 1** — Khởi động Next.js nếu server chưa chạy. Giữ cửa sổ này mở.

```powershell
Set-Location 'D:\Projects\todart\server'
bun run dev
```

**Terminal 2** — Mở Samsung Remote Test Lab và kết nối Remote Debug Bridge (RDB). Khi RDB đã nhận Galaxy, bỏ qua `adb connect`.

```powershell
Set-Location 'D:\Projects\todart\mobile'
Invoke-RestMethod 'http://localhost:3000/api/v1/health'
adb devices -l
```

Kiểm tra `data.status` trả về `ok`. Dùng ID ở cột đầu của dòng có trạng thái `device`. Ví dụ dưới đây dùng `localhost:30311`. Khi RDB đổi cổng, chỉ cần sửa dòng đầu.

```powershell
$androidDeviceId = 'localhost:30311'
adb -s $androidDeviceId reverse tcp:3000 tcp:3000
flutter run -d $androidDeviceId --dart-define-from-file=env/dev.json
```

Cổng `30311` chọn Galaxy của phiên RDB. Lệnh `adb reverse` nối cổng `3000` trên Galaxy tới Next.js trên PC. Sau khi kết nối lại RDB, chạy lại cả khối lệnh trên.

| Khi đang phát triển | Thao tác trong terminal Flutter |
| --- | --- |
| Sửa chữ, màu hoặc bố cục | Nhấn `r` để hot reload và giữ state |
| Cần chạy lại `main()` hoặc `initState()` | Nhấn `R` để hot restart |
| Đổi JSON, thêm plugin native hoặc app báo thiếu cả hai biến | Nhấn `q`, sau đó chạy lại lệnh đầy đủ có `--dart-define-from-file=env/dev.json` |

## Đọc mã nguồn

Bắt đầu ở [main.dart](lib/main.dart). Để theo dõi cách một thao tác trên UI đi tới backend, mở lần lượt [TaskEditor](lib/tasks/task_editor.dart) → [TaskController](lib/tasks/task_controller.dart) → [TaskRepository](lib/tasks/task_repository.dart) → [ApiClient](lib/core/api_client.dart).

| Thư mục | Nội dung |
| --- | --- |
| [lib/auth](lib/auth) | Form đăng nhập, Google Sign-In, phiên Riverpod và lưu token bằng Flutter Secure Storage |
| [lib/core](lib/core) | Cấu hình môi trường, HTTP với Dio, giao diện và tùy chọn người dùng |
| [lib/tasks](lib/tasks) | Model, bản nháp, phân trang, tìm kiếm, lịch và Kanban |
| [lib/categories](lib/categories) · [lib/profile](lib/profile) | Quản lý danh mục và hồ sơ |
| [lib/stats](lib/stats) | Tổng quan từ API và biểu đồ theo ngày, danh mục |
| [test](test) | Unit test và widget test với dữ liệu giả |

## Khóa ký release

[Gradle của Todart](android/app/build.gradle.kts) đọc `android/key.properties` rồi ký trong lúc build. Nếu thiếu file này, Flutter vẫn có thể xuất `app-release.apk` chưa ký. Android sẽ từ chối cài file đó. Xem [quy trình ký Android của Flutter](https://docs.flutter.dev/deployment/android#sign-the-app).

### 1. Tạo hoặc khôi phục keystore

**Khi đã có khóa Todart** — Trên máy mới, khôi phục đúng file `todart.jks` từ bản sao an toàn vào `%USERPROFILE%\.android\todart.jks`. Dùng lại alias và mật khẩu cũ. Nếu đã lưu khóa ở nơi khác, giữ nguyên vị trí đó và sửa `$key` ở bước 2 và 3. Chuyển thẳng đến bước 2.

**Chỉ khi Todart chưa có khóa release** — Dùng thư mục `.android` có sẵn trong hồ sơ Windows. Nếu chưa có, hoàn thành thiết lập Android SDK trước. Dùng khóa riêng cho Todart, giữ nguyên khóa HomeSpace và `debug.keystore`.

```powershell
& {
    $key = Join-Path $env:USERPROFILE '.android\todart.jks'
    if (Test-Path -LiteralPath $key) { throw 'Đã có khóa Todart. Chuyển sang bước 2.' }
    & "$env:JAVA_HOME\bin\keytool.exe" -genkeypair -v -storetype JKS `
        -keystore $key -alias todart -keyalg RSA -keysize 2048 `
        -validity 10000 -dname 'CN=Todart,OU=Mobile,O=Todart,C=VN'
    if ($LASTEXITCODE -ne 0) { throw 'Tạo keystore thất bại.' }
}
```

Nhập và xác nhận mật khẩu khi terminal hỏi. Nếu muốn dùng cùng mật khẩu cho key và keystore, nhấn Enter khi `keytool` hỏi mật khẩu riêng cho alias. Sao lưu file JKS ở nơi an toàn và lưu mật khẩu trong trình quản lý mật khẩu. Các lần cập nhật APK cần cùng khóa ký.

### 2. Kết nối Gradle với khóa trên máy

Chạy một lần trên mỗi máy. Khối này tạo file mẫu nếu còn thiếu và mở bằng Notepad. Nếu chuyển máy, kiểm tra lại `storeFile` vì tên tài khoản Windows có thể thay đổi.

```powershell
Set-Location 'D:\Projects\todart\mobile'
$key = Join-Path $env:USERPROFILE '.android\todart.jks'
if (-not (Test-Path -LiteralPath $key -PathType Leaf)) { throw 'Chưa tìm thấy khóa Todart.' }
if (-not (Test-Path -LiteralPath 'android/key.properties')) {
    # Giữ đúng đường dẫn nếu tên tài khoản Windows có dấu.
    $path = [regex]::Replace($key.Replace('\', '/'), '[^\x00-\x7F]', {
        param($match)
        '\u{0:X4}' -f [int][char]$match.Value
    })
    @(
        "storeFile=$path"
        'keyAlias=todart'
        'storePassword='
        'keyPassword='
    ) | Set-Content -LiteralPath 'android/key.properties' -Encoding ASCII
}
notepad.exe .\android\key.properties
```

Điền `storePassword` và `keyPassword` ngay sau dấu `=` rồi lưu. Nếu dùng chung mật khẩu, điền giống nhau ở cả hai dòng. Giữ đường dẫn tuyệt đối với dấu `/`, ví dụ `C:/Users/nvmin/.android/todart.jks`. File cấu hình chứa mật khẩu trên máy. Không gửi file này hoặc keystore cho người cài app.

### 3. Kiểm tra chứng chỉ và Google Login

```powershell
Set-Location 'D:\Projects\todart\mobile'
$key = Join-Path $env:USERPROFILE '.android\todart.jks'
git check-ignore android/key.properties env/dev.json env/prod.json
& "$env:JAVA_HOME\bin\keytool.exe" -list -v -keystore $key -alias todart
```

- Git phải liệt kê cả ba file. Ghi lại dấu vân tay SHA-1 và SHA-256 của chứng chỉ để đối chiếu.
- Trong Google Cloud, mở dự án chứa Web Client ID của backend. Vào **Google Auth Platform → Clients**, kiểm tra hoặc tạo OAuth client loại **Android** cho package `com.fluttermastery.todo_app` và SHA-1 release. Xem [Google Sign-In cho Android](https://pub.dev/packages/google_sign_in_android).
- Khi đổi máy và dùng lại khóa release, SHA-1 release giữ nguyên. Nếu đăng nhập Google ở chế độ debug trên máy mới, kiểm tra thêm SHA-1 của khóa debug máy đó. Sau khi Flutter đã tạo Gradle wrapper, có thể xem cả hai bằng `.\android\gradlew.bat -p android signingReport`.

## Build và kiểm tra APK

Thực hiện mỗi lần phát hành. Khi gửi bản cập nhật, giữ applicationId và khóa ký, tăng số sau dấu `+` trong [pubspec.yaml](pubspec.yaml), ví dụ `1.0.0+1` → `1.0.1+2`.

Chạy trọn khối PowerShell sau trong cùng cửa sổ. Nếu gặp lỗi, dừng và sửa lỗi trước khi gửi file. Thư mục build có thể còn APK cũ.

```powershell
& {
    Set-Location 'D:\Projects\todart\mobile'
    $ErrorActionPreference = 'Stop'
    $tools = Join-Path $env:ANDROID_HOME 'build-tools\36.0.0'
    $apk = 'build\app\outputs\flutter-apk\app-release.apk'
    foreach ($file in 'android/key.properties', 'env/prod.json', "$tools\apksigner.bat", "$tools\zipalign.exe") {
        if (-not (Test-Path -LiteralPath $file -PathType Leaf)) { throw "Thiếu $file" }
    }
    $config = Get-Content -Raw -LiteralPath env/prod.json | ConvertFrom-Json
    if ($config.API_BASE_URL -cne 'https://todart-alpha.vercel.app/api/v1') { throw 'Sai URL production.' }
    if (-not $config.GOOGLE_WEB_CLIENT_ID) { throw 'Thiếu Web Client ID cho Google Login.' }

    flutter pub get
    if ($LASTEXITCODE -ne 0) { throw 'Không tải được các package.' }
    flutter analyze
    if ($LASTEXITCODE -ne 0) { throw 'Kiểm tra lại kết quả analyze.' }
    flutter test
    if ($LASTEXITCODE -ne 0) { throw 'Có test chưa qua.' }

    flutter build apk --release --dart-define-from-file=env/prod.json
    if ($LASTEXITCODE -ne 0) { throw 'Build thất bại.' }
    & "$tools\apksigner.bat" verify --verbose --print-certs $apk
    if ($LASTEXITCODE -ne 0) { throw 'Chữ ký APK không hợp lệ. Kiểm tra android/key.properties.' }
    & "$tools\zipalign.exe" -c -P 16 4 $apk
    if ($LASTEXITCODE -ne 0) { throw 'APK chưa được căn chỉnh đúng.' }
    Get-FileHash -LiteralPath $apk -Algorithm SHA256
}
```

**Chỉ gửi `build\app\outputs\flutter-apk\app-release.apk` khi các lệnh thành công và SHA-256 của chứng chỉ khớp với khóa release ở bước 3.** Khi so sánh, bỏ qua dấu `:` và chữ hoa/thường. Mã SHA-256 từ `Get-FileHash` dùng để kiểm tra file sau khi tải, khác với dấu vân tay chứng chỉ.

Có thể chạy lại [apksigner verify](https://developer.android.com/tools/apksigner) và [zipalign -c](https://developer.android.com/tools/zipalign) để kiểm tra APK có sẵn. Cả hai lệnh trên chỉ đọc file.

## Cài trên Android

- Người nhận chỉ cần APK đã xác minh, điện thoại Android 7.0 trở lên với kiến trúc tương thích và Internet để gọi API. Đổi điện thoại không cần tạo khóa hoặc cài Flutter.
- Mở APK đã tải, cấp quyền cài từ nguồn đó nếu tin cậy, sau đó tắt lại quyền. Người phát triển có thể dùng `adb devices -l` rồi `adb -s $androidDeviceId install -r .\build\app\outputs\flutter-apk\app-release.apk` sau khi chọn đúng ID.
- Mở Todart, đăng nhập và tạo một việc. Tải lại [web Vercel](https://todart-alpha.vercel.app) bằng cùng tài khoản để đối chiếu. Xem thêm [checklist trên Galaxy](docs/checklist.md).

| Hiện tượng | Cách xử lý |
| --- | --- |
| Android báo gói không hợp lệ | Kiểm tra chữ ký của chính file đã gửi. Nếu `DOES NOT VERIFY`, kiểm tra bước 2 rồi build lại. Nếu chữ ký đúng, đối chiếu hash file tải về và phiên bản Android. |
| `INSTALL_FAILED_UPDATE_INCOMPATIBLE` | Kiểm tra khóa ký của bản đã cài. Nếu là bản debug, sao lưu dữ liệu trước khi gỡ vì gỡ ứng dụng sẽ xóa dữ liệu cục bộ. |
| `INSTALL_FAILED_VERSION_DOWNGRADE` | Tăng version code lên cao hơn bản đã cài và build lại. |
| Email hoạt động nhưng Google chỉ lỗi ở release | Đối chiếu SHA-1 của APK với OAuth client Android, package và Web Client ID trong `env/prod.json`. |
