# Todart Mobile · 30 tính năng từ bản web

Ứng dụng hiện là Flutter Counter trên Android. Đích đến là đăng nhập trên Galaxy, tạo một việc, mở Todart web bằng cùng tài khoản và thấy đúng việc đó sau khi tải lại. Hai ứng dụng dùng chung API Next.js và dữ liệu MongoDB.

**Bắt đầu** bằng cách mở `D:\Projects\todart\mobile` trong Orca, sao chép riêng khối **01** vào chat. Đọc diff, tự chạy và thử theo dòng **Đạt khi**. Khi sẵn sàng mới gửi khối tiếp theo. Có thể mở chat mới ở bất kỳ bài nào. Mỗi prompt gọi lại quy ước trong chính file này.

| Chặng | Kết quả có thể thử |
| --- | --- |
| 01–03 | Giao diện đăng nhập, kiểm tra form và kết nối Galaxy với API |
| 04–09 | Email, phiên đăng nhập, Google và hồ sơ |
| 10–16 | Lấy đủ dữ liệu, thêm, sửa, đổi trạng thái, xóa và đánh dấu |
| 17–22 | Hạn, checklist, nhân bản và quản lý danh mục |
| 23–26 | Tìm kiếm, bộ lọc, lịch tuần và bảng kéo thả |
| 27–30 | Thống kê, cá nhân hóa và kiểm tra toàn bộ luồng |

## Quy ước chung cho Agent

- Bạn là mentor Flutter cho người đã làm React Native và TypeScript. Chỉ triển khai **một** số bài được gửi, kế thừa code hiện tại. Đọc `AGENTS.md` áp dụng, phần chung này, mục tương ứng và những file cần dùng. Không tạo cả bộ khung tương lai, không làm các nút giả. Nếu thiếu kết quả tiên quyết, nêu đúng phần còn thiếu.
- Bắt đầu từ `lib/main.dart`, `pubspec.yaml` và `test/widget_test.dart` của package `todo_app`. Giữ cách import Material đang hoạt động trong dự án. Tách màn hình hoặc widget khi có nhu cầu thực tế. Tên gợi ý trong bài là đường dẫn tương đối với `lib/`. Tái sử dụng file tương đương nếu đã có. Giữ API và web ở `../server` nguyên trạng.
- Viết định danh tiếng Anh và giao diện tiếng Việt. Đặt comment tiếng Việt ngay trên hàm, widget, state, lifecycle, API call hoặc cú pháp mới quan trọng. Giải thích ngắn tại sao dùng, cách hoạt động, liên hệ RN/TS và lỗi dễ gặp. Không chú thích từng dòng. Mỗi bài chọn một điểm mới để người học thử sửa.
- UI theo web với màu tím `#6554DA`, nền sáng, chữ `#20243A`, màu báo trễ `#CE474D`. Chuyển sidebar thành Drawer hoặc sheet, modal thành form cuộn được trên điện thoại. Ưu tiên vùng chạm đủ lớn, nhãn cho icon, SafeArea và bàn phím. Chỉ hiện hành động đã hoạt động.
- Dùng local state cho form, Riverpod cho phiên và dữ liệu dùng chung, Dio cho HTTP. Tách widget khỏi lời gọi API. Một nguồn dữ liệu cho danh sách, bảng và biểu đồ. Chỉ thêm package đúng lúc. Nếu thiếu dependency, đưa lệnh PowerShell cụ thể để tôi tự chạy, không tự cài, không sửa lockfile bằng tay. Kiểm tra phiên bản trong pubspec trước khi dùng API thư viện.
- Viết hoặc cập nhật test nhỏ cho logic mới và sửa test cũ nếu UI thay đổi. Dùng dữ liệu giả trong test, tránh gọi Atlas, Google hay tài khoản thật. Tôi tự chạy app, backend, test, analyze và build. Agent chỉ đọc, viết code và kiểm tra diff. Không đọc `.env`, không in token, mật khẩu hay nội dung đăng nhập.
- Làm việc trong Git tại `mobile` trên `master`. Khi hoàn thành, tự kiểm tra diff, stage đúng file bài này, commit, push `origin master` và xác nhận hash remote. Không tạo nhánh, PR, force push hay đưa file build vào Git. Giữ nguyên thay đổi ngoài bài. Không đánh dấu đã chạy test nếu tôi chưa chạy.
- Trả lời ngắn với **Completed**, **Important Files** theo thứ tự nên đọc, **Key Knowledge** gồm 3 ý, **Run It Yourself** với lệnh đầy đủ, **Expected Result** với một thao tác thử, **Git** với mã commit và kết quả push, **Next Lesson** chỉ nêu tên bài sau. Dừng lại.

### Đối chiếu web và API

Khi có thư mục `../server`, chỉ đọc phần liên quan. Nếu chỉ clone repo mobile thì dùng thông tin dưới đây và [Swagger](http://localhost:3000/swagger) hoặc [OpenAPI JSON](http://localhost:3000/api/openapi.json) khi server chạy.

| Cần xem | Nguồn trong `../server/` |
| --- | --- |
| Đăng nhập, màu, kiểu chữ | `app/page.tsx`, `app/globals.css` |
| Kiểu dữ liệu, ngày giờ, tải trang, thông báo lỗi | `app/model.ts`, `lib/validation.ts` |
| Điều hướng, tìm kiếm, lưu và nhân bản | `app/workspace.tsx` |
| Form việc, danh mục và hồ sơ | `app/editors.tsx` |
| Thẻ việc, bảng và biểu đồ | `app/views.tsx` |
| API, phiên và Google | `app/api/openapi.json/route.ts`, `lib/auth.ts`, `lib/google.ts` |

- Các đường dẫn API bên dưới nối vào `API_BASE_URL` đã gồm `/api/v1`. Thành công trả `{data}`, danh sách việc thêm `meta` gồm `page, limit, total, totalPages`. Lỗi có `error.code`, `error.message` và đôi khi `error.fields`. Hiển thị thông báo dễ hiểu và giữ bản nháp khi lỗi. Chặn gửi lặp và bỏ kết quả cũ khi đổi phiên.
- Mobile dùng `Authorization: Bearer <accessToken>` cho API riêng tư. Đăng ký, đăng nhập email và Google trả `data.user`, `data.accessToken`, `data.expiresAt`. Không dùng cookie của web hay tự tạo refresh token. Dùng tài khoản thử nghiệm trên thiết bị từ xa. Đăng xuất và xóa dữ liệu ứng dụng trước khi trả thiết bị.
- ID là chuỗi. API xác định chủ sở hữu từ phiên. Không gửi `id`, `userId`, `createdAt`, `updatedAt`, `completedAt` trong body ghi. PATCH chỉ gửi trường thay đổi. Bỏ qua trường để giữ nguyên, gửi `null` để gỡ `description`, `categoryId` hoặc `dueDate`. Chỉ cập nhật UI bằng dữ liệu server xác nhận. Thao tác thất bại phải còn đường thử lại.

### Lệnh cho người học

**Bài 01–02** · Nếu app đang chạy, nhấn `r` để hot reload hoặc `R` để khởi động lại khi đổi widget gốc. Khi mở PowerShell mới, giữ RDB và Web Client kết nối rồi chạy từng khối. Serial ví dụ lấy từ phiên trước. Nếu đổi cổng, thay đúng một dòng theo cột đầu có trạng thái `device`. Khi RDB đã nhận thiết bị, bỏ qua `adb connect`.

```powershell
Set-Location 'D:\Projects\todart\mobile'
adb devices -l
$androidDeviceId = 'localhost:55719'
flutter devices
flutter run -d $androidDeviceId
```

### Hai môi trường trên Galaxy

Từ bài 03 chọn một trong hai lệnh chạy bên dưới. Bài 01–02 chỉ có giao diện nên vẫn chạy được khi thiếu file cấu hình. Flutter đọc file JSON lúc biên dịch qua `lib/core/config/app_config.dart`. Khi đổi môi trường, dừng app bằng `q` rồi chạy lại lệnh đầy đủ.

Nếu vừa clone repo, sao chép `env/example.json` thành `env/dev.json` và `env/prod.json`. Dev giữ `http://127.0.0.1:3000/api/v1`, prod đặt `API_BASE_URL` thành `https://todart-alpha.vercel.app/api/v1`. Từ bài 08, điền `GOOGLE_WEB_CLIENT_ID` bằng Web Client ID trùng với `GOOGLE_CLIENT_ID` của backend tương ứng. Không đưa mật khẩu, client secret, URI MongoDB hay JWT vào app. Git chỉ lưu file mẫu.

**Prod · Vercel** dùng HTTPS trực tiếp. Chỉ cần RDB để chạy app trên Galaxy, không cần reverse hay khởi động Next.js trên máy. Dùng tài khoản thử vì thao tác ghi tác động đến dữ liệu trên server. Chọn file prod vẫn có thể chạy Flutter ở chế độ debug.

```powershell
Set-Location 'D:\Projects\todart\mobile'
flutter run -d $androidDeviceId --dart-define-from-file=env/prod.json
```

**Dev · Local** dùng backend trên PC. Chạy trong cửa sổ riêng nếu chưa mở.

```powershell
Set-Location 'D:\Projects\todart\server'
bun run dev
```

Trong cửa sổ mobile, dừng lần chạy cũ bằng `q`. Lệnh dưới dùng cổng 3000 của backend. Cổng RDB chỉ dùng chọn Galaxy. Nếu RDB không hỗ trợ reverse, dùng URL HTTPS của backend đã deploy kèm `/api/v1`. Không dùng `10.0.2.2` cho Galaxy từ xa.

```powershell
Set-Location 'D:\Projects\todart\mobile'
Invoke-RestMethod 'http://localhost:3000/api/v1/health'
adb -s $androidDeviceId reverse tcp:3000 tcp:3000
adb -s $androidDeviceId reverse --list
flutter run -d $androidDeviceId --dart-define-from-file=env/dev.json
```

Khi thêm plugin native, chạy lại cả lệnh `flutter run`. Sau khi đổi phiên RDB, kiểm tra serial và thiết lập lại reverse nếu dùng dev. Kiểm tra code trong thư mục mobile bằng `flutter analyze` và `flutter test`.

**Google trên web** dùng redirect URI `http://localhost:3000/api/auth/callback/google` và `https://todart-alpha.vercel.app/api/auth/callback/google`. Trên Vercel đặt `APP_URL=https://todart-alpha.vercel.app` cho Production rồi deploy lại backend. Mobile gửi ID token đến `POST /auth/google` dưới tiền tố `/api/v1`.

## Prompt từng bài

### 01 · Màn hình đăng nhập Todart

```text
Triển khai duy nhất bài 01 “Màn hình đăng nhập Todart” trong Todart Mobile. Đọc phần Quy ước chung cho Agent ở docs/todo.md. Bắt đầu từ app Counter hiện có.

Thay Flutter Counter trong main.dart bằng TodartApp và auth/login_screen.dart. Dựa vào page.tsx và globals.css, dựng logo đơn giản, “Chào mừng trở lại”, email, mật khẩu và nút hiện/ẩn mật khẩu. Chưa gửi form hay gọi API. Thay test đếm số bằng test màn hình và nút hiện/ẩn. Giải thích widget tree, build và setState so với useState.

Đạt khi mở Galaxy thấy form, nhập mật khẩu rồi đổi ẩn/hiện mà vẫn giữ chữ. Bàn phím không gây tràn.
```

### 02 · Form và kiểm tra dữ liệu

```text
Triển khai duy nhất bài 02 “Form và kiểm tra dữ liệu” trong Todart Mobile. Đọc phần Quy ước chung cho Agent ở docs/todo.md. Kế thừa đến bài 01 trên master.

Trên màn hình 01, dùng Form, GlobalKey, TextFormField và focus để chuyển từ email sang mật khẩu. Trim email, kiểm tra định dạng, giữ nguyên mật khẩu dài 8–128 ký tự. Dispose controller. Dùng nút “Kiểm tra thông tin” để hiển thị trạng thái hợp lệ cục bộ, chưa chuyển màn hình. So sánh với controlled input và useRef.

Đạt khi email thiếu @ hoặc mật khẩu 7 ký tự hiện lỗi đúng ô. Sửa đúng thì hết lỗi, không tạo phiên.
```

### 03 · Galaxy gọi API thật

```text
Triển khai duy nhất bài 03 “Galaxy gọi API thật” trong Todart Mobile. Đọc phần Quy ước chung cho Agent ở docs/todo.md. Kế thừa đến bài 02 trên master.

Dùng flutter pub add dio. Thêm core/api_client.dart dùng AppConfig.apiBaseUrl từ lib/core/config/app_config.dart, kiểm tra URL, giữ đúng tiền tố /api/v1, cấu hình timeout và ánh xạ DioException. Thêm quyền INTERNET trong AndroidManifest chính, chỉ cho phép HTTP tới 127.0.0.1 trong cấu hình debug khi cần. Trên form 02 thêm thao tác kiểm tra kết nối chỉ ở debug, gọi GET /health và đọc data.status. Tách lỗi cấu hình, mất mạng và lỗi server. Đối chiếu Dio với Axios và Future với Promise.

Đạt khi Galaxy báo kết nối thành công khi API trả ok. URL sai báo lỗi và cho thử lại. Test bằng client giả, không gọi mạng khi build widget.
```

### 04 · Đăng nhập email

```text
Triển khai duy nhất bài 04 “Đăng nhập email” trong Todart Mobile. Đọc phần Quy ước chung cho Agent ở docs/todo.md. Kế thừa đến bài 03 trên master.

Dùng flutter pub add flutter_riverpod. Tạo auth/session.dart, auth/auth_controller.dart và ProviderScope. Đổi nút kiểm tra form thành “Đăng nhập”, POST /auth/login với email và password qua Dio của 03. Parse user, accessToken và expiresAt. Dùng Riverpod quản lý phiên trong RAM, root hiển thị lời chào theo tên hoặc form. Khóa nút khi chờ, xử lý 401 sai mật khẩu và 429. Chưa lưu máy. So sánh ref.watch và ref.read với selector và action.

Đạt khi đăng nhập bằng tài khoản email đã tạo trên Swagger và thấy màn hình chào. Sai mật khẩu vẫn ở form, bấm nhanh hai lần chỉ gửi một request.
```

### 05 · Tạo tài khoản

```text
Triển khai duy nhất bài 05 “Tạo tài khoản” trong Todart Mobile. Đọc phần Quy ước chung cho Agent ở docs/todo.md. Kế thừa đến bài 04 trên master.

Mở rộng form 04 theo page.tsx. Chuyển giữa “Đăng ký ngay” và “Đăng nhập”. Khi đăng ký, thêm name đã trim dài 1–80 ký tự và POST /auth/register với name, email, password. Dùng lại cách tạo phiên 04. Hiện lỗi trùng email 409, giữ email khi đổi chế độ và dọn lỗi cũ. Không tự đăng nhập lần hai.

Đạt khi email mới vào thẳng màn hình chào. Đăng ký trùng cho phép quay lại đăng nhập. Kiểm tra bằng fake hoặc sau khi khởi động lại app.
```

### 06 · Khôi phục phiên an toàn

```text
Triển khai duy nhất bài 06 “Khôi phục phiên an toàn” trong Todart Mobile. Đọc phần Quy ước chung cho Agent ở docs/todo.md. Kế thừa đến bài 05 trên master.

Dùng flutter pub add flutter_secure_storage. Tạo auth/session_store.dart và nối vào controller 05. Lưu token cùng expiresAt sau khi xác thực. Khởi động có trạng thái chờ, kiểm tra hạn rồi GET /users/me với Bearer để khôi phục user gồm id, name, email, bio nullable. Hết hạn hoặc 401 thì xóa phiên. Lỗi mạng cho thử lại, giữ token. So sánh secure storage với Keychain/Keystore trong RN.

Đạt khi đóng hẳn rồi mở app vẫn thấy đúng tên. Fake storage với token hết hạn về form. Mất mạng lúc mở app có nút thử lại.
```

### 07 · Đăng xuất và xử lý 401

```text
Triển khai duy nhất bài 07 “Đăng xuất và xử lý 401” trong Todart Mobile. Đọc phần Quy ước chung cho Agent ở docs/todo.md. Kế thừa đến bài 06 trên master.

Đưa việc gắn Bearer vào Dio interceptor dùng chung cho API riêng tư đúng origin. Tránh phụ thuộc vòng giữa Dio và auth. POST /auth/logout khi nhấn Đăng xuất. Dọn token, dữ liệu và điều hướng cũ cả khi lỗi mạng, báo rõ nếu chưa hủy được phiên trên server. Chỉ xử lý 401 của phiên hiện tại một lần, loại trừ login và request cũ. Không thêm refresh token. So sánh với Axios interceptor.

Đạt khi đăng xuất về form, nhấn Back không mở lại dữ liệu. Hai phản hồi 401 đồng thời chỉ thoát một lần. 401 cũ không làm mất phiên mới.
```

### 08 · Đăng nhập Google Android

```text
Triển khai duy nhất bài 08 “Đăng nhập Google Android” trong Todart Mobile. Đọc phần Quy ước chung cho Agent ở docs/todo.md. Kế thừa đến bài 07 trên master.

Dùng flutter pub add google_sign_in và API đúng phiên bản đã cài. Thêm nút “Tiếp tục với Google” như web. Dùng AppConfig.googleWebClientId làm serverClientId. Hướng dẫn tôi lấy SHA-1 bằng .\android\gradlew.bat -p android signingReport và tạo OAuth Android cho com.fluttermastery.todo_app. POST /auth/google với idToken của Google rồi dùng phiên Todart như 06. Xử lý hủy, thiếu cấu hình, 409 và lỗi dịch vụ Google. Không nhúng client secret, không đi qua callback web. Đưa lệnh chạy với --dart-define-from-file theo môi trường.

Đạt khi hủy chọn tài khoản vẫn ở form. Google hợp lệ vào đúng hồ sơ web. Nếu RDB không cho đăng nhập Google, dùng fake để kiểm tra luồng và ghi rõ chưa thử OAuth thật.
```

### 09 · Hồ sơ cá nhân

```text
Triển khai duy nhất bài 09 “Hồ sơ cá nhân” trong Todart Mobile. Đọc phần Quy ước chung cho Agent ở docs/todo.md. Kế thừa đến bài 08 trên master.

Từ giao diện đã đăng nhập, tạo profile/profile_screen.dart mở qua avatar chữ cái hoặc icon mặc định. Dùng dữ liệu GET /users/me, cho sửa name 1–80 và bio tối đa 300 ký tự, email chỉ đọc. PATCH /users/me, gửi bio null khi xóa. Cập nhật user trong phiên bằng phản hồi. Giữ nút đăng xuất. Dùng Navigator.push/pop và kiểm tra mounted sau await.

Đạt khi lưu tên mới, quay lại thấy tên đổi ngay. Xóa bio và mở lại vẫn trống. Hủy sửa không đổi dữ liệu.
```

### 10 · Danh sách công việc thật

```text
Triển khai duy nhất bài 10 “Danh sách công việc thật” trong Todart Mobile. Đọc phần Quy ước chung cho Agent ở docs/todo.md. Kế thừa đến bài 09 trên master.

Thay lời chào bằng tasks/task_list_screen.dart và giữ lối vào hồ sơ. Tạo Task, TaskStep bất biến cùng enum trạng thái và ưu tiên theo model.ts. Map id, userId, title, description, dueDate, categoryId, status, priority, starred, steps, completedAt, createdAt, updatedAt. Các trường nullable phải đọc được null. Tạo tasks/task_repository.dart và AsyncNotifier theo user gọi GET /tasks?page=1&limit=100. Vẽ TaskCard bằng ListView.builder, ValueKey(id), nhãn tiếng Việt, có loading, empty, lỗi và retry. Chỉ đọc trang đầu ở bài này. So sánh với FlatList và TanStack Query.

Đạt khi tài khoản mới thấy trạng thái rỗng. Tạo thử một việc trên web rồi mở lại app thấy tiêu đề. Test map in_progress và hạn null.
```

### 11 · Đọc đủ trang và kéo để làm mới

```text
Triển khai duy nhất bài 11 “Đọc đủ trang và kéo để làm mới” trong Todart Mobile. Đọc phần Quy ước chung cho Agent ở docs/todo.md. Kế thừa đến bài 10 trên master.

Mở rộng repository 10 đọc tiếp từng page đến meta.totalPages, mỗi lần limit=100 như model.ts. Gộp theo id, giữ thứ tự, kết thúc đúng khi không có việc. Chỉ công bố danh sách đầy đủ khi thành công. Thêm RefreshIndicator kể cả danh sách rỗng, giữ dữ liệu cũ khi refresh lỗi và bỏ phản hồi của lần tải trước hoặc user trước. Bộ lọc và biểu đồ sau này dùng toàn bộ danh sách.

Đạt khi hai trang dữ liệu giả có chung một ID chỉ hiển thị một thẻ cho ID đó. Kéo làm mới thấy việc vừa thêm trên web. Đổi tài khoản không còn dữ liệu cũ.
```

### 12 · Tạo công việc

```text
Triển khai duy nhất bài 12 “Tạo công việc” trong Todart Mobile. Đọc phần Quy ước chung cho Agent ở docs/todo.md. Kế thừa đến bài 11 trên master.

Thêm nút + và tasks/task_editor.dart dạng bottom sheet cuộn được. Dùng Form cho title đã trim 1–160 ký tự, description nullable tối đa 4000, priority low/medium/high và status todo/in_progress/done. Mặc định medium và todo. POST /tasks, nhận 201 rồi thêm đúng một bản ghi theo id vào controller 11. Không gửi các trường chưa hỗ trợ. Dùng callback và SnackBar, giữ nội dung nếu request lỗi.

Đạt khi tiêu đề trống bị chặn. Lưu một việc ưu tiên Cao, thấy thẻ mới trên Galaxy và trên web sau tải lại.
```

### 13 · Xem và sửa công việc

```text
Triển khai duy nhất bài 13 “Xem và sửa công việc” trong Todart Mobile. Đọc phần Quy ước chung cho Agent ở docs/todo.md. Kế thừa đến bài 12 trên master.

Chạm tiêu đề để GET /tasks/{id} và dùng lại editor 12 với bản nháp riêng. PATCH /tasks/{id} chỉ gửi phần thay đổi, gửi description null nếu xóa. Giữ nguyên hạn, sao và checklist đã tạo trên web. Thay phần tử theo id bằng phản hồi, xử lý 404 bằng thông báo và tải lại. So sánh copyWith với object spread, phân biệt null và bỏ qua.

Đạt khi sửa tên, xóa mô tả rồi mở lại vẫn đúng. Hủy sửa giữ nguyên thẻ. Dữ liệu ngoài form còn nguyên.
```

### 14 · Hoàn thành và mở lại

```text
Triển khai duy nhất bài 14 “Hoàn thành và mở lại” trong Todart Mobile. Đọc phần Quy ước chung cho Agent ở docs/todo.md. Kế thừa đến bài 13 trên master.

Trong TaskCard và controller 13, thêm nút tròn đổi done về todo hoặc trạng thái khác sang done. Chạm nhãn để chọn Chưa làm, Đang làm, Hoàn thành. Dùng PATCH /tasks/{id}/status chỉ gửi status, chờ phản hồi rồi cập nhật kể cả completedAt. Không tự tạo mốc thời gian. Chặn nhấn lặp trên cùng thẻ và thêm nhãn trợ năng.

Đạt khi chọn in_progress, hoàn thành rồi mở lại. Sau refresh là todo với completedAt null. API lỗi giữ trạng thái cũ.
```

### 15 · Xóa có xác nhận

```text
Triển khai duy nhất bài 15 “Xóa có xác nhận” trong Todart Mobile. Đọc phần Quy ước chung cho Agent ở docs/todo.md. Kế thừa đến bài 14 trên master.

Thêm Xóa trong editor sửa, dùng showDialog<bool> xác nhận xóa cả công việc và các bước. Chỉ DELETE /tasks/{id} sau xác nhận. Khi thành công đóng editor và loại đúng id, khi lỗi giữ thẻ và cho thử lại. Nếu việc đã bị xóa ở web, đồng bộ lại khi 404. So sánh Future của dialog với callback Alert trong RN.

Đạt khi bấm Hủy hoặc Back không gửi DELETE. Xác nhận xóa một việc thử, kéo refresh thấy việc đã biến mất.
```

### 16 · Đánh dấu công việc

```text
Triển khai duy nhất bài 16 “Đánh dấu công việc” trong Todart Mobile. Đọc phần Quy ước chung cho Agent ở docs/todo.md. Kế thừa đến bài 15 trên master.

Thêm icon sao có tooltip bật/tắt trên thẻ và trường starred trong editor. Dùng chung PATCH /tasks/{id} với body chỉ gồm starred khi đổi nhanh. Cho tạo mới có sao, mặc định false. Không kích hoạt mở editor khi chạm sao. Đừng tạo danh sách sao riêng.

Đạt khi bật sao, đổi tên, refresh vẫn có sao. Nếu PATCH lỗi giữ giá trị cũ. Web hiển thị cùng kết quả sau tải lại.
```

### 17 · Ngày giờ và quá hạn

```text
Triển khai duy nhất bài 17 “Ngày giờ và quá hạn” trong Todart Mobile. Đọc phần Quy ước chung cho Agent ở docs/todo.md. Kế thừa đến bài 16 trên master.

Trong editor dùng showDatePicker và showTimePicker. Chọn ngày chưa có giờ thì mặc định 23:59 địa phương như editors.tsx. Gửi dueDate dạng UTC ISO 8601, hiển thị theo giờ máy, gỡ hạn bằng null. Viết hàm dùng lại trong tasks/task_dates.dart nhận now để test. Trên thẻ hiện Hôm nay, Ngày mai hoặc ngày cụ thể. Báo quá hạn khi có hạn trước now và chưa done.

Đạt khi tạo việc lúc 00:15 giờ máy, tải lại vẫn đúng ngày. Việc quá hạn đã done không báo đỏ. Xóa hạn giữ được sau refresh.
```

### 18 · Checklist và tiến độ

```text
Triển khai duy nhất bài 18 “Checklist và tiến độ” trong Todart Mobile. Đọc phần Quy ước chung cho Agent ở docs/todo.md. Kế thừa đến bài 17 trên master.

Trong editor 17, cho thêm, sửa, tích và bỏ từng bước trên bản nháp. Mỗi bước có title trim 1–160 và done kiểu bool. Tối đa 30 bước. Khi lưu, gửi cả mảng steps nếu thay đổi, gửi [] để xóa hết. Hiện số đã xong/tổng trên thẻ khi có bước. Giải thích copy danh sách lồng nhau và lý do tránh sửa trực tiếp object trong state.

Đạt khi tạo 3 bước, tích 2 thấy 2/3. Hủy sửa không đổi tiến độ. Xóa bước cuối rồi lưu vẫn đúng sau refresh. Không tự đổi status của việc.
```

### 19 · Nhân bản

```text
Triển khai duy nhất bài 19 “Nhân bản” trong Todart Mobile. Đọc phần Quy ước chung cho Agent ở docs/todo.md. Kế thừa đến bài 18 trên master.

Thêm Nhân bản trong editor sửa theo workspace.tsx. Mở bản nháp mới từ việc gốc, nối “ (bản sao)” và giới hạn title 160 ký tự. Đặt status todo, reset done của từng bước, giữ mô tả, ưu tiên, sao, hạn và categoryId. Chưa gửi API đến lúc Lưu. Dùng POST /tasks với dữ liệu được phép, không mang id hoặc mốc thời gian cũ.

Đạt khi nhân bản một việc đã xong có checklist. Hủy không tạo thêm việc. Lưu tạo ID mới và các bước chưa tích, bản gốc giữ nguyên.
```

### 20 · Danh mục và gắn việc

```text
Triển khai duy nhất bài 20 “Danh mục và gắn việc” trong Todart Mobile. Đọc phần Quy ước chung cho Agent ở docs/todo.md. Kế thừa đến bài 19 trên master.

Tạo categories/category.dart và controller theo phiên cho GET /categories. Hiện tên, chấm màu #RRGGBB trên thẻ và bộ chọn trong editor. Gửi categoryId khi tạo hoặc sửa, null khi bỏ. Có lựa chọn Không có danh mục. Nếu danh mục bị xóa ở web, xử lý ID cũ an toàn và cho tải lại. Tạo một danh mục thử bằng Swagger nếu cần.

Đạt khi gắn việc vào Học tập rồi gỡ. Tải lại thấy đúng tên, màu và trạng thái. Không có danh mục vẫn tạo được việc.
```

### 21 · Tạo và sửa danh mục

```text
Triển khai duy nhất bài 21 “Tạo và sửa danh mục” trong Todart Mobile. Đọc phần Quy ước chung cho Agent ở docs/todo.md. Kế thừa đến bài 20 trên master.

Thêm màn quản lý danh mục từ menu, dùng chung form tên và chọn màu theo model.ts. Name trim 1–60, color dạng #RRGGBB. POST /categories để tạo, GET /categories/{id} khi mở sửa và PATCH /categories/{id} với phần thay đổi. Xử lý trùng tên 409 tại form. Làm mới danh sách dùng ở 20, giữ thứ tự theo tên.

Đạt khi tạo được danh mục Học tập màu #7063EB, đổi tên và màu. Tất cả thẻ liên quan đổi theo. Trùng tên không đóng form.
```

### 22 · Xóa danh mục, giữ công việc

```text
Triển khai duy nhất bài 22 “Xóa danh mục, giữ công việc” trong Todart Mobile. Đọc phần Quy ước chung cho Agent ở docs/todo.md. Kế thừa đến bài 21 trên master.

Trong màn 21, xác nhận rõ chỉ xóa danh mục. DELETE /categories/{id} một lần, đọc data.detached. Làm mới danh mục và những việc bị gỡ liên kết, bỏ lựa chọn không còn hợp lệ. Không gửi DELETE hay hàng loạt PATCH cho tasks. Nếu đồng bộ lại lỗi, cho tải lại thay vì gửi lặp lệnh xóa.

Đạt khi xóa danh mục chứa hai việc mà cả hai việc còn nguyên và không có danh mục. Thử Hủy và lỗi mạng.
```

### 23 · Tìm kiếm, lọc và sắp xếp

```text
Triển khai duy nhất bài 23 “Tìm kiếm, lọc và sắp xếp” trong Todart Mobile. Đọc phần Quy ước chung cho Agent ở docs/todo.md. Kế thừa đến bài 22 trên master.

Tạo hàm thuần tasks/task_filters.dart trên danh sách đầy đủ 11. Tìm không phân biệt hoa thường trong title, description và steps.title. Kết hợp status, priority, categoryId kể cả chưa phân loại. Cho chọn Mới nhất, Hạn gần nhất với null cuối, Ưu tiên cao, Tên A–Z. Sắp xếp trên bản sao, có nút xóa bộ lọc và trạng thái không có kết quả. So sánh derived state với selector bên React.

Đạt khi từ khóa chỉ có trong checklist vẫn tìm thấy. Kết hợp hai điều kiện, xóa lọc khôi phục đủ việc. Không gọi mạng theo từng phím.
```

### 24 · Các nhóm việc nhanh

```text
Triển khai duy nhất bài 24 “Các nhóm việc nhanh” trong Todart Mobile. Đọc phần Quy ước chung cho Agent ở docs/todo.md. Kế thừa đến bài 23 trên master.

Thêm Drawer chọn Tất cả công việc, Hôm nay, Đã đánh dấu, Quá hạn, Đã hoàn thành hoặc từng danh mục theo workspace.tsx. Áp dụng nhóm trước bộ lọc 23, đổi nhóm xóa truy vấn cũ. Hôm nay tính cả việc đã xong có hạn trong ngày. Hiện tiến độ nhóm. Mở form tạo từ nhóm thì điền sẵn ngày hôm nay lúc 23:59, sao hoặc danh mục tương ứng. Nếu việc mới không thuộc nhóm, cho thấy nó ở Tất cả.

Đạt khi việc hôm nay đã xong xuất hiện ở Hôm nay và Đã hoàn thành. Bỏ sao trong Đã đánh dấu làm thẻ rời nhóm mà vẫn còn trong Tất cả.
```

### 25 · Lịch 7 ngày tới

```text
Triển khai duy nhất bài 25 “Lịch 7 ngày tới” trong Todart Mobile. Đọc phần Quy ước chung cho Agent ở docs/todo.md. Kế thừa đến bài 24 trên master.

Thêm mục 7 ngày tới vào Drawer 24. Dùng ngày địa phương từ hôm nay đến hết ngày thứ sáu sau hôm nay. Hiện 7 ô ngày cuộn ngang với số việc mỗi ngày. Chọn ngày để lọc, nhấn lại bỏ chọn. Khi thêm từ lịch, dùng ngày đang chọn hoặc ngày mai nếu chưa chọn, mặc định 23:59. Tính lại ngày khi quay về app. Dùng chung logic 17.

Đạt khi lịch qua cuối tháng vẫn hiện việc hôm nay và ngày +6, loại ngày +7 và việc chưa có hạn. Tạo việc từ ô thứ ba có đúng hạn.
```

### 26 · Bảng Kanban trên điện thoại

```text
Triển khai duy nhất bài 26 “Bảng Kanban trên điện thoại” trong Todart Mobile. Đọc phần Quy ước chung cho Agent ở docs/todo.md. Kế thừa đến bài 25 trên master.

Cho đổi Danh sách/Bảng như views.tsx. Dùng chung kết quả lọc, thẻ và controller. Bảng có ba cột cuộn ngang theo status và số việc mỗi cột. Dùng LongPressDraggable và DragTarget để đổi cột qua thao tác 14. Cho đổi qua menu nếu không kéo được. Không gửi request cho cùng trạng thái. Nút + trong cột đặt sẵn status.

Đạt khi chuyển việc từ Chưa làm sang Đang làm, đổi về danh sách và refresh vẫn đúng. Thử lỗi API và đổi trạng thái bằng menu.
```

### 27 · Tổng quan tiến độ

```text
Triển khai duy nhất bài 27 “Tổng quan tiến độ” trong Todart Mobile. Đọc phần Quy ước chung cho Agent ở docs/todo.md. Kế thừa đến bài 26 trên master.

Thêm mục Thống kê, tạo stats/summary_screen.dart. GET /dashboard/summary cho total, todo, inProgress, done, overdue. Vẽ thẻ số và thanh phần trăm hoàn thành, không chia cho 0. Làm mới khi mở lại sau CRUD hoặc kéo refresh. Không để bộ lọc màn công việc ảnh hưởng số tổng. Tách loading, lỗi và thử lại.

Đạt khi tài khoản rỗng hiện 0%. Hoàn thành một việc rồi vào lại thấy done tăng. Đối chiếu số liệu với Swagger cùng tài khoản.
```

### 28 · Biểu đồ tuần và theo danh mục

```text
Triển khai duy nhất bài 28 “Biểu đồ tuần và theo danh mục” trong Todart Mobile. Đọc phần Quy ước chung cho Agent ở docs/todo.md. Kế thừa đến bài 27 trên master.

Mở rộng 27 theo Insights trong views.tsx. Dùng toàn bộ task và danh mục cùng phiên đã tải đủ trang, không thêm API. Vẽ 7 cột số việc hoàn thành từ 6 ngày trước đến hôm nay theo completedAt giờ địa phương. Thiếu completedAt thì chỉ tính tổng nếu done. Hiện số done/tổng của từng danh mục. Dùng widget sẵn có, số và nhãn đọc được, xử lý cột bằng 0.

Đạt khi việc hoàn thành sát nửa đêm được tính đúng ngày, danh mục rỗng hiện 0/0 và việc cũ thiếu completedAt không tạo cột sai. Tổng dashboard và biểu đồ không phụ thuộc tìm kiếm hay trang đầu.
```

### 29 · Giao diện tối và tùy chọn

```text
Triển khai duy nhất bài 29 “Giao diện tối và tùy chọn” trong Todart Mobile. Đọc phần Quy ước chung cho Agent ở docs/todo.md. Kế thừa đến bài 28 trên master.

Tạo theme sáng/tối của Todart theo globals.css và đặt nút chuyển ở màn đăng nhập lẫn khu vực riêng. Dùng flutter pub add shared_preferences nếu chưa có. Chỉ lưu theme và lựa chọn Danh sách/Bảng. Đọc khi mở lại, dùng mặc định nếu giá trị hỏng. Giữ token ở secure storage. Kiểm tra form, thẻ, bảng, thống kê với màn hẹp, chữ lớn và bàn phím.

Đạt khi chọn giao diện tối và Bảng, đóng mở app vẫn giữ hai tùy chọn. Đổi tài khoản không thấy nội dung người trước. Nút và thông báo lỗi còn đọc được.
```

### 30 · Kiểm tra luồng hoàn chỉnh và chuẩn bị APK

```text
Triển khai duy nhất bài 30 “Kiểm tra luồng hoàn chỉnh và chuẩn bị APK” trong Todart Mobile. Đọc phần Quy ước chung cho Agent ở docs/todo.md. Kế thừa đến bài 29 trên master.

Rà test/ và bổ sung đúng phần thiếu bằng fake cho phiên, hai tài khoản, phân trang, CRUD, hết hạn, thống kê và một widget flow đăng nhập → tạo → hoàn thành → đăng xuất. Đưa checklist đối chiếu Galaxy với web qua refresh. Rà tên hiển thị Todart, quyền INTERNET và cấu hình release bắt buộc HTTPS thật, không mặc định localhost, IP nội bộ hay emulator. Hướng dẫn tôi tự chạy flutter analyze, flutter test, signingReport, cấu hình ký ngoài Git và flutter build apk --release --dart-define-from-file=env/prod.json. Nhắc SHA-1 release cho Google. Không tự build, đổi applicationId hay sửa backend.

Đạt khi checklist có đủ bước để tôi tự xác minh APK cài được, A thấy dữ liệu của A trên web, B không thấy dữ liệu A và đăng xuất xong mở lại vẫn ở form. Dừng ở bài cuối.
```
