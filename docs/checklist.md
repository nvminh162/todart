# Todart Android · Kiểm tra bài 30

## 1. Chuẩn bị

**Chạy nhanh trong Orca** từ thư mục `mobile`. Nếu dùng chung Web Client ID với Next.js local, chạy `.\run.ps1 -SyncOnly` khi đổi ID. Lệnh này ghi lại cả hai file JSON từ `../server/.env`, dùng cổng của `APP_URL` cho dev và giữ URL Vercel cho prod. Bỏ qua đồng bộ nếu hai môi trường có ID riêng.

Chạy `adb devices -l` rồi dùng ID của phiên hiện tại, ví dụ `.\run.ps1 localhost:30311` cho Next.js trên PC hoặc `.\run.ps1 localhost:30311 prod` cho Vercel. Script tự truyền file cấu hình và chỉ chạy `adb reverse` ở dev. Đổi cấu hình thì bấm `q` và chạy lại.

Từ thư mục mobile, giữ `env/prod.json` và `env/dev.json` trên máy. Nếu thiếu file, sao chép `env/example.json` theo [hướng dẫn môi trường](todo.md#hai-môi-trường-trên-galaxy). Bản prod dùng `https://todart-alpha.vercel.app/api/v1`. Để dùng Google, điền `GOOGLE_WEB_CLIENT_ID` bằng **Web Client ID** được backend chấp nhận. Dữ liệu biên dịch vào APK có thể đọc được. Chỉ đặt thông tin công khai tại đây.

```powershell
Set-Location 'D:\Projects\todart\mobile'
flutter pub get
flutter analyze
flutter test
adb devices -l
```

Mở RDB và Samsung Web Client, giữ Galaxy mở khóa. Dùng đúng dòng có trạng thái `device`. Khi RDB tự nhận máy thì bỏ qua bước kết nối ADB thủ công. Đoạn này tự lấy cổng khi có đúng một Galaxy qua RDB.

```powershell
$devices = @(adb devices | ForEach-Object {
  if ($_ -match '^(localhost:\d+)\s+device\s*$') { $Matches[1] }
})
if ($devices.Count -ne 1) { throw 'Cần đúng một Galaxy đang online qua RDB.' }
$androidDeviceId = $devices[0]
.\run.ps1 $androidDeviceId
```

Cần dừng phiên cũ bằng `q` rồi chạy lại khi thay plugin hoặc file cấu hình. Lệnh trên cần Next.js local đang chạy. Khi chủ động kiểm tra Vercel bằng `.\run.ps1 $androidDeviceId prod`, dùng tài khoản thử nghiệm vì bản debug vẫn ghi dữ liệu thật.

## 2. Đối chiếu với web

- [ ] Đăng ký A trên Android. Thử sai mật khẩu, đăng nhập đúng rồi mở lại app để kiểm tra khôi phục phiên. Sửa tên, xóa giới thiệu, tải lại web bằng A.
- [ ] Tạo danh mục Học tập, một việc ưu tiên cao có sao, hạn 00:15 và ba bước. Tích hai bước và lưu. Tải lại [Todart web](https://todart-alpha.vercel.app) bằng A, kiểm tra ngày giờ khi cả hai máy cùng múi giờ và tiến độ 2/3.
- [ ] Sửa việc trên web, kéo làm mới trên Galaxy. Tìm theo nội dung một bước, thử lọc, đổi nhóm, xem lịch bảy ngày. Dữ liệu giữa hai thiết bị đồng bộ sau khi tải lại.
- [ ] Chuyển Bảng, nhấn giữ và kéo sang cột khác hoặc dùng menu trạng thái. Hoàn thành rồi xem thống kê tuần và danh mục. Bật giao diện tối, mở lại ứng dụng.
- [ ] Nhân bản, kiểm tra bản sao chưa tích bước nào. Hủy xóa rồi xóa bản sao. Xóa danh mục và kiểm tra bản gốc vẫn còn.
- [ ] Thử mất kết nối khi lưu. Form còn dữ liệu và cho thử lại. Đăng xuất A, nhấn Back rồi mở lại app. Đăng nhập B, kiểm tra danh sách, danh mục và thống kê đều thuộc B.
- [ ] Thử hủy và đăng nhập Google bằng tài khoản thử đã cấu hình. Nếu máy lab giới hạn Google Play Services, dùng máy Android cá nhân. Đăng xuất và xóa dữ liệu Todart trên Galaxy trước khi trả máy.

## 3. Tự ký và build khi cần

Giữ nguyên applicationId `com.fluttermastery.todo_app`. Xem [hướng dẫn ký Android của Flutter](https://docs.flutter.dev/deployment/android#sign-the-app). Nếu đã có khóa của app, dùng lại. Với app mới, tạo khóa bên ngoài repo một lần và lưu bản sao an toàn.

```powershell
Set-Location 'D:\Projects\todart\mobile'
New-Item -ItemType Directory -Force -Path 'D:\Keys'
& 'D:\AppData\Android\Android Studio\jbr\bin\keytool.exe' -genkeypair -v -keystore 'D:\Keys\todart.jks' -storetype JKS -keyalg RSA -keysize 2048 -validity 10000 -alias todart
```

Tạo `android/key.properties` trên máy. Điền bốn dòng với `storeFile=D:/Keys/todart.jks`, `keyAlias=todart`, `storePassword` và `keyPassword` theo dạng tên=giá trị. Không đặt dấu nháy quanh giá trị. File này và khóa ký phải nằm ngoài commit.

```powershell
git check-ignore android/key.properties env/dev.json env/prod.json
.\android\gradlew.bat -p android signingReport
```

Đối chiếu alias và SHA-1 của cả debug lẫn release. Trong cùng Google Cloud project với Web Client ID, tạo OAuth client loại Android tương ứng từng cặp applicationId và SHA-1. Xem [thiết lập Google Sign-In Android](https://pub.dev/packages/google_sign_in_android). Không dùng client secret trong mobile.

Chỉ tiếp tục khi đã có chữ ký release. Kiểm tra URL rồi tự build nếu muốn.

```powershell
$config = Get-Content -Raw env/prod.json | ConvertFrom-Json
if ($config.API_BASE_URL -ne 'https://todart-alpha.vercel.app/api/v1') { throw 'Kiểm tra API_BASE_URL cho prod.' }
flutter build apk --release --dart-define-from-file=env/prod.json
adb -s $androidDeviceId install -r .\build\app\outputs\flutter-apk\app-release.apk
```

Bản debug và bản release có thể khác chữ ký. Nếu Android báo xung đột chữ ký, hãy dùng thiết bị thử sạch hoặc sao lưu dữ liệu cần thiết trước khi gỡ bản debug. Mở Todart từ launcher, lặp lại các mục A/B và Google ở trên. Kiểm tra không còn nút kiểm tra kết nối debug.
