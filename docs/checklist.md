# Todart Android · Kiểm tra bài 30

## 1. Chuẩn bị

**Chạy local** dùng `env/dev.json` và Next.js trên PC ở cổng 3000. **Build APK release** dùng `env/prod.json` và API Vercel. Quản lý hai file riêng trong thư mục `mobile/env`.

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
adb -s $androidDeviceId reverse tcp:3000 tcp:3000
flutter run -d $androidDeviceId --dart-define-from-file=env/dev.json
```

Dừng phiên cũ bằng `q` rồi chạy lại lệnh đầy đủ khi thay plugin hoặc file cấu hình. Nếu Next.js chưa chạy, mở PowerShell riêng tại `D:\Projects\todart\server` và chạy `bun run dev`.

## 2. Đối chiếu với web

- [ ] Đăng ký A trên Android. Thử sai mật khẩu, đăng nhập đúng rồi mở lại app để kiểm tra khôi phục phiên. Sửa tên, xóa giới thiệu, tải lại web bằng A.
- [ ] Tạo danh mục Học tập, một việc ưu tiên cao có sao, hạn 00:15 và ba bước. Tích hai bước và lưu. Tải lại [web local](http://localhost:3000) bằng A, kiểm tra ngày giờ khi cả hai máy cùng múi giờ và tiến độ 2/3. Với APK release, đối chiếu trên [web Vercel](https://todart-alpha.vercel.app).
- [ ] Sửa việc trên web, kéo làm mới trên Galaxy. Tìm theo nội dung một bước, thử lọc, đổi nhóm, xem lịch bảy ngày. Dữ liệu giữa hai thiết bị đồng bộ sau khi tải lại.
- [ ] Chuyển Bảng, nhấn giữ và kéo sang cột khác hoặc dùng menu trạng thái. Hoàn thành rồi xem thống kê tuần và danh mục. Bật giao diện tối, mở lại ứng dụng.
- [ ] Nhân bản, kiểm tra bản sao chưa tích bước nào. Hủy xóa rồi xóa bản sao. Xóa danh mục và kiểm tra bản gốc vẫn còn.
- [ ] Thử mất kết nối khi lưu. Form còn dữ liệu và cho thử lại. Đăng xuất A, nhấn Back rồi mở lại app. Đăng nhập B, kiểm tra danh sách, danh mục và thống kê đều thuộc B.
- [ ] Thử hủy và đăng nhập Google bằng tài khoản thử đã cấu hình. Nếu máy lab giới hạn Google Play Services, dùng máy Android cá nhân. Đăng xuất và xóa dữ liệu Todart trên Galaxy trước khi trả máy.

## 3. Tự ký và build khi cần

1. Trên [máy Windows mới](../README.md#chuẩn-bị-máy-build), chuẩn bị SDK và khôi phục cấu hình prod.
2. [Thiết lập khóa ký release](../README.md#khóa-ký-release). Dùng lại keystore Todart nếu đã có.
3. [Build và kiểm tra APK](../README.md#build-và-kiểm-tra-apk). Chỉ tiếp tục khi chữ ký đúng và kiểm tra căn chỉnh thành công.
4. [Cài trên Android](../README.md#cài-trên-android), mở Todart từ launcher và thử lại các mục A/B và Google ở trên với web Vercel. Kiểm tra nút kiểm tra kết nối debug đã ẩn.
