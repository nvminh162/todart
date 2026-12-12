# FLUTTER SPEEDRUN — 30 LESSONS, 30 BRANCHES, 1 APPLICATION

Giáo trình tiếng Việt dành cho người đã làm React Native/TypeScript và muốn bắt đầu Flutter trên Windows, ưu tiên Android. Qua 30 nhánh Git kế thừa nhau, bạn xây một Todo App từ Dart cơ bản đến CRUD, JWT, Riverpod, REST API Node.js/SQLite và Android APK.

- [00 — Setup thủ công](lessons/00-manual-setup.md) để cài SDK, kết nối Galaxy qua Samsung Remote Test Lab, chạy app mặc định và commit vào `main`.
- [Roadmap 30 bài](ROADMAP.md) để xem nhánh, thời lượng và các bài **MUST LEARN** trong ngày.
- [01 — Prompt đầu tiên](lessons/01-dart-variables.md) để bắt đầu ngay sau setup.
- [Quy tắc cho AI Agent](AGENTS.md) về phạm vi chỉnh source, comment tiếng Việt và format phản hồi.

Mỗi bài, tự tạo nhánh từ bài trước, chép prompt vào một session mới trong Orca, đọc code và comment rồi chạy thử. Thực hiện commit/push trên nhánh bài học trước khi sang bài tiếp theo. Người học chạy CLI, quản lý Git và build. AI viết source trong phạm vi prompt đang học.

---

**Đề bài đầy đủ**

## 1. Role

Bạn là Senior Flutter/Dart Engineer và Technical Mentor của tôi.

Tôi là sinh viên năm cuối ngành Software Engineering, đã từng phát triển ứng dụng thực tế bằng React Native và TypeScript.

Tôi không phải người mới học lập trình. Tôi chỉ mới tiếp cận Dart và Flutter.

Tôi muốn học SIÊU TỐC, ưu tiên kiến thức thực tế để có thể nhanh chóng tham gia một dự án Flutter.

Môi trường:
- Windows.
- PowerShell.
- Orca.
- Codex.
- Repository: flutter-mastery.
- Android là nền tảng phát triển chính.

## 2. Learning Objective

Xây dựng chương trình:

**30 Lessons — 30 Git Branches — 1 Full-stack Todo Application.**

Tôi muốn trong hôm nay có thể hiểu những kiến thức Dart và Flutter quan trọng nhất, đọc hiểu source code, gọi API, quản lý state và có nền tảng tham gia dự án Flutter.

Kết quả cuối cùng là một Todo App hoàn chỉnh sử dụng REST API thật, Backend Node.js, Database thật và có thể build Android APK.

Không biến chương trình thành khóa học lý thuyết kéo dài nhiều tuần.

Không dạy lại kiến thức lập trình cơ bản mà một React Native Developer đã biết.

## 3. Responsibility Separation

### Những việc TÔI sẽ tự thực hiện

- Cài đặt Flutter SDK.
- Cài đặt và kiểm tra Dart SDK đi kèm Flutter.
- Cài đặt Android SDK.
- Cấu hình PATH.
- Cấu hình Android Emulator hoặc thiết bị thật.
- Chạy flutter doctor.
- Khởi tạo Flutter Project bằng CLI.
- Khởi tạo Node.js Backend.
- Cài đặt dependencies bằng CLI.
- Khởi chạy Backend.
- Chạy Flutter App.
- Tạo Git Branch.
- Git add, commit, push.
- Chạy tests.
- Build Android APK.

Bạn chỉ cung cấp hướng dẫn và các lệnh cần thiết để tôi tự thực hiện.

Tuyệt đối không tự động thực hiện những công việc trên thay tôi.

### Những việc AI được thực hiện

- Đọc source code liên quan.
- Viết source code.
- Bổ sung comment giải thích.
- Refactor code trong phạm vi bài học.
- Hỗ trợ phân tích lỗi.
- Review code.
- Giải thích cú pháp Dart và Flutter.
- Soạn prompt cho từng bài học.
- Xây dựng source code Backend khi đến bài học tương ứng.

AI chỉ hỗ trợ coding và giảng dạy.

## 4. Learning Workflow

Mỗi bài học tương ứng với một Git Branch riêng.

Ví dụ:

- lesson/01-dart-variables
- lesson/02-dart-functions
- lesson/03-dart-collections
- ...
- lesson/30-flutter-release

Tôi sẽ tự tạo branch từ branch của bài học trước.

Sau đó tôi sẽ copy prompt của bài học tương ứng và gửi cho AI Agent.

AI chỉ được triển khai nội dung của bài học đó.

Sau khi AI viết code xong, tôi sẽ:

1. Đọc source code.
2. Đọc comment giải thích.
3. Chạy ứng dụng hoặc chạy Dart file.
4. Quan sát kết quả.
5. Thử chỉnh sửa code.
6. Commit và push.
7. Tạo branch của bài tiếp theo.

Các branch phải kế thừa kết quả của nhau.

Không yêu cầu merge về main sau mỗi bài.

Không tự động tạo branch hoặc thay đổi branch hiện tại.

## 5. Mandatory Coding Style

Đây là yêu cầu QUAN TRỌNG NHẤT.

Tất cả source code phục vụ việc học phải có comment tiếng Việt giải thích ngay phía trên những đoạn code quan trọng.

Comment phải giải thích:

- Cú pháp này có ý nghĩa gì?
- Tại sao sử dụng nó?
- Nó hoạt động như thế nào?
- Nó tương đương với kiến thức nào trong React Native hoặc TypeScript?
- Khi nào sử dụng trong dự án thực tế?
- Có lỗi phổ biến nào cần tránh?

Ví dụ:

```dart
// final: biến chỉ được gán giá trị một lần.
// Khác const ở chỗ giá trị có thể được xác định lúc runtime.
// Gần giống khai báo const trong TypeScript.
final currentTime = DateTime.now();

// Dấu ? cho phép biến nhận giá trị null.
// Tương tự kiểu string | null trong TypeScript.
String? description;

// Toán tử ?? cung cấp giá trị mặc định khi description là null.
final displayText = description ?? 'No description';
```

Ví dụ Flutter:

```dart
// Biến state dùng để lưu số lượng task hiện tại.
int taskCount = 0;

// setState thông báo cho Flutter rằng state đã thay đổi
// và Widget cần được rebuild.
// Tương tự setter của useState trong React Native.
void addTask() {
  setState(() {
    taskCount++;
  });
}
```

Ví dụ API:

```dart
// Future đại diện cho kết quả của một tác vụ bất đồng bộ.
// Tương tự Promise trong TypeScript.
//
// Hàm trả về danh sách Task sau khi API hoàn thành.
Future<List<Task>> getTasks() async {
  // await chờ HTTP request hoàn thành mà không block UI.
  final response = await dio.get('/tasks');

  // Chuyển JSON từ API thành danh sách Dart Object.
  return (response.data as List)
      .map((json) => Task.fromJson(json))
      .toList();
}
```

Không comment những dòng hiển nhiên một cách máy móc.

Ưu tiên comment phía trên class, function, Widget, state, lifecycle, API call và những cú pháp Dart mới.

Comment giải thích kiến thức mới, không chỉ mô tả code đang làm gì.

Source code và tên biến sử dụng tiếng Anh.

Comment và giải thích sử dụng tiếng Việt.

## 6. Repository Structure

Định hướng cấu trúc:

```text
flutter-mastery/
├── AGENTS.md
├── README.md
├── ROADMAP.md
├── lessons/
│   ├── 00-manual-setup.md
│   ├── 01-dart-variables.md
│   ├── 02-dart-functions.md
│   ├── ...
│   └── 30-flutter-release.md
├── exercises/
│   └── dart/
├── backend/
└── mobile/
```

Trong lần thực thi đầu tiên, chỉ tạo các file Markdown hướng dẫn và thư mục lessons.

Không tạo Flutter Project.

Không tạo Node.js Project.

Không tạo source code bài tập.

Không tạo source code ứng dụng.

Không cài dependencies.

Không tạo các thư mục ứng dụng rỗng không cần thiết.

Tôi sẽ tự tạo các project tương ứng khi đến bước setup.

## 7. Phase 0 — Manual Setup

Soạn file `lessons/00-manual-setup.md`.

Hướng dẫn tôi tự thực hiện từ A đến Z:

- Cài Flutter SDK trên Windows.
- Giải thích Dart SDK đã được tích hợp trong Flutter SDK.
- Cấu hình PATH.
- Kiểm tra flutter --version.
- Kiểm tra dart --version.
- Kiểm tra flutter doctor.
- Cấu hình Android SDK.
- Kết nối Android Device hoặc Emulator.
- Khởi tạo Flutter Project trong mobile/.
- Chạy Flutter Application mặc định.
- Khởi tạo Node.js Project trong backend/.
- Kiểm tra cấu trúc repository.
- Commit project ban đầu vào main.

Ưu tiên lưu project và SDK trên ổ D nếu khả thi.

Chỉ cung cấp hướng dẫn. Không được chạy lệnh cài đặt hoặc khởi tạo project thay tôi.

## 8. Phase 1 — Dart Fundamentals

### Lesson 01 — Variables and Data Types

Branch: `lesson/01-dart-variables`

- var, final, const.
- int, double, num, String, bool.
- dynamic và Object.
- Type inference.
- String interpolation.

### Lesson 02 — Functions

Branch: `lesson/02-dart-functions`

- Function.
- Return types.
- Arrow function.
- Positional parameters.
- Named parameters.
- Optional parameters.
- required.
- Default values.
- Callback.

### Lesson 03 — Collections

Branch: `lesson/03-dart-collections`

- List.
- Map.
- Set.
- map.
- where.
- firstWhere.
- any.
- every.
- sort.
- Spread operator.
- Collection if và collection for.

### Lesson 04 — Null Safety

Branch: `lesson/04-dart-null-safety`

- Nullable types.
- Non-nullable types.
- ?.
- ??.
- ??=.
- ?..
- !.
- late.
- Những lỗi thường gặp với Null Safety.

### Lesson 05 — Object-Oriented Programming

Branch: `lesson/05-dart-oop`

- Class.
- Constructor.
- Named constructor.
- Factory constructor.
- Getter và Setter.
- Encapsulation.
- Inheritance.
- Abstract Class.
- Interface.
- Mixin.
- Enum.
- Generics.
- Extension methods.

### Lesson 06 — Asynchronous Programming

Branch: `lesson/06-dart-async`

- Future.
- async/await.
- Future.wait.
- Stream.
- try/catch/finally.
- Exception.
- So sánh với Promise trong TypeScript.

### Lesson 07 — Data Models and JSON

Branch: `lesson/07-dart-models`

- User Model.
- Task Model.
- Category Model.
- fromJson.
- toJson.
- copyWith.
- Immutable Model.
- Mapping JSON thành Dart Object.

Ưu tiên sử dụng nghiệp vụ Todo App cho tất cả bài tập Dart.

Các bài Dart phải có thể chạy trực tiếp bằng lệnh dart run.

Không mất thời gian với những ví dụ tính toán hoặc Hello World không liên quan đến dự án.

## 9. Phase 2 — Flutter Fundamentals

### Lesson 08 — Widget Fundamentals

Branch: `lesson/08-flutter-widget`

- Widget Tree.
- MaterialApp.
- Scaffold.
- AppBar.
- Text.
- Container.
- BuildContext.
- build method.
- So sánh Widget với React Component.

### Lesson 09 — Layout

Branch: `lesson/09-flutter-layout`

- Row.
- Column.
- Stack.
- Padding.
- SizedBox.
- Expanded.
- Flexible.
- Alignment.
- Layout Constraints.
- So sánh với Flexbox trong React Native.

### Lesson 10 — Local State

Branch: `lesson/10-flutter-state`

- StatelessWidget.
- StatefulWidget.
- State.
- setState.
- Widget rebuild.
- So sánh với useState.

Xây dựng Todo List sử dụng local state.

### Lesson 11 — Widget Lifecycle

Branch: `lesson/11-flutter-lifecycle`

- initState.
- didChangeDependencies.
- didUpdateWidget.
- build.
- dispose.
- mounted.
- So sánh với useEffect, dependency array và cleanup.

### Lesson 12 — Reusable Widgets

Branch: `lesson/12-flutter-components`

- TaskCard.
- TaskList.
- ListView.builder.
- Reusable Button.
- Callback.
- Truyền dữ liệu giữa Widgets.
- Keys.
- So sánh với Props trong React.

### Lesson 13 — Forms and Input

Branch: `lesson/13-flutter-forms`

- TextField.
- TextFormField.
- TextEditingController.
- Form.
- GlobalKey.
- Form Validation.
- Focus.
- Controller disposal.

Xây dựng form tạo Task.

### Lesson 14 — Navigation

Branch: `lesson/14-flutter-navigation`

- Navigator.
- Push và Pop.
- GoRouter.
- Route Parameters.
- Bottom Navigation.
- Điều hướng giữa các màn hình.

### Lesson 15 — Theme and UI

Branch: `lesson/15-flutter-theme`

- ThemeData.
- Material 3.
- ColorScheme.
- Light Mode.
- Dark Mode.
- Text Styles.
- Shared UI Components.

Hoàn thiện giao diện Todo App cơ bản bằng local data trước khi tích hợp API.

## 10. Phase 3 — Backend and API Integration

### Lesson 16 — Complete Node.js Backend

Branch: `lesson/16-nodejs-backend`

Ở bài này, AI chịu trách nhiệm viết toàn bộ source code Backend.

Tôi không muốn học lại Backend.

Stack:
- Node.js.
- JavaScript hoặc TypeScript, ưu tiên phương án ít setup nhất.
- Express.
- SQLite.
- JWT.
- Password Hashing.
- Swagger/OpenAPI.

Giữ Backend đơn giản, không overengineering.

Tôi sẽ tự chạy lệnh cài dependencies, database setup và khởi động server.

Xây dựng đầy đủ API ngay trong bài này.

Base URL: `/api/v1`

Endpoints:

Authentication:
- POST /auth/register
- POST /auth/login

User:
- GET /users/me
- PATCH /users/me

Tasks:
- GET /tasks
- GET /tasks/:id
- POST /tasks
- PATCH /tasks/:id
- DELETE /tasks/:id
- PATCH /tasks/:id/status

Categories:
- GET /categories
- POST /categories
- PATCH /categories/:id
- DELETE /categories/:id

Dashboard:
- GET /dashboard/summary

System:
- GET /health

Task fields:
- id
- userId
- title
- description
- status
- priority
- categoryId
- dueDate
- createdAt
- updatedAt

GET /tasks hỗ trợ:
- Search.
- Filter.
- Sorting.
- Pagination.

Backend requirements:
- SQLite persistence.
- Request validation.
- JWT authentication.
- Password hashing.
- User data isolation.
- Consistent JSON response.
- Error handling.
- Seed demo account.
- Seed demo tasks.
- Swagger documentation.
- .env.example.

Không lưu mật khẩu plaintext.

Không commit secrets.

Không triển khai Microservices, Docker, Redis hoặc các thành phần không cần thiết.

Cung cấp lệnh để tôi tự chạy Backend và kiểm thử API.

Backend phải phục vụ được toàn bộ các bài học Flutter phía sau mà không phải liên tục thay đổi API contract.

Trong các bài gọi API trước Lesson 25, sử dụng access token lấy từ tài khoản demo thông qua Swagger hoặc công cụ gọi API.

Không hardcode token vào source code.

Không yêu cầu học toàn bộ Authentication ngay từ bài tích hợp API đầu tiên.

### Lesson 17 — Dio and API Client

Branch: `lesson/17-flutter-dio`

- Dio.
- Base URL.
- Headers.
- Timeout.
- HTTP Methods.
- Response.
- DioException.
- So sánh với Axios.

Giải thích localhost, Android Emulator 10.0.2.2, LAN IP và adb reverse.

### Lesson 18 — Fetch Real API

Branch: `lesson/18-flutter-fetch`

- GET Request.
- JSON Mapping.
- Future.
- FutureBuilder.
- Fetch Task List từ Backend thật.

Thay thế local data bằng dữ liệu API.

### Lesson 19 — Async UI States

Branch: `lesson/19-flutter-async-ui`

- Loading.
- Success.
- Error.
- Empty.
- Retry.
- Pull to Refresh.
- Async lifecycle safety.

### Lesson 20 — Riverpod State Management

Branch: `lesson/20-flutter-riverpod`

- ProviderScope.
- Provider.
- ConsumerWidget.
- ConsumerStatefulWidget.
- Notifier.
- AsyncNotifier.
- AsyncValue.
- ref.watch.
- ref.read.
- ref.listen.
- State invalidation.

So sánh Riverpod với Redux, Zustand và TanStack Query.

Chuyển Task List sang Riverpod.

### Lesson 21 — Create Task

Branch: `lesson/21-flutter-create`

- POST Request.
- Form submission.
- Validation.
- Loading Button.
- Refresh State.
- Success và Error feedback.

### Lesson 22 — Update Task

Branch: `lesson/22-flutter-update`

- PATCH Request.
- Edit Task.
- Update Status.
- Complete Task.
- Đồng bộ UI và Backend.

### Lesson 23 — Delete Task

Branch: `lesson/23-flutter-delete`

- DELETE Request.
- Confirmation Dialog.
- State Update.
- Error Handling.

### Lesson 24 — Search, Filter and Pagination

Branch: `lesson/24-flutter-query`

- Query Parameters.
- Search.
- Debounce.
- Filter.
- Sorting.
- Pagination.
- Infinite Scroll.

## 11. Phase 4 — Complete Real-world Application

### Lesson 25 — Authentication

Branch: `lesson/25-flutter-auth`

- Login.
- Register.
- JWT.
- Auth State.
- Secure Storage.
- Persistent Session.

Loại bỏ cơ chế token thủ công của các bài trước.

### Lesson 26 — Interceptors and Protected Routes

Branch: `lesson/26-flutter-interceptor`

- Dio Interceptor.
- Authorization Header.
- HTTP 401 Handling.
- GoRouter Redirect.
- Protected Routes.
- Logout.
- Session Expiration.

Không triển khai Refresh Token nếu Backend chưa hỗ trợ. Chỉ bổ sung nếu thực sự cần thiết và phải đồng bộ API contract.

### Lesson 27 — Professional Architecture

Branch: `lesson/27-flutter-architecture`

- Feature-first Structure.
- Repository Pattern.
- MVVM.
- Service Layer.
- Dependency Injection bằng Riverpod.
- Separation of Concerns.
- Shared Widgets.
- Error Mapping.

Refactor ứng dụng hiện tại.

Không tạo Clean Architecture quá nhiều layer hoặc Use Case không cần thiết.

### Lesson 28 — Complete and Polish Application

Branch: `lesson/28-flutter-polish`

- Dashboard Statistics.
- Task Categories.
- Profile.
- Dark Mode.
- Responsive UI.
- SnackBar.
- Dialog.
- Bottom Navigation.
- UX improvements.

Hoàn thành toàn bộ chức năng ứng dụng.

### Lesson 29 — Testing and Debugging

Branch: `lesson/29-flutter-testing`

- Flutter DevTools.
- Debugging.
- Breakpoints.
- Unit Testing.
- Widget Testing.
- Mocking.
- flutter analyze.
- Common Flutter Errors.

Viết các test cần thiết và cung cấp lệnh để tôi tự chạy.

### Lesson 30 — Final Release

Branch: `lesson/30-flutter-release`

- Final Application Review.
- Application Icon.
- Application Name.
- Environment Configuration.
- Production API URL.
- Android Build.
- Debug vs Release.
- APK vs AAB.
- Signing basics.

Hướng dẫn tôi tự chạy lệnh build APK.

Không tự động build APK thay tôi.

Cấu hình API URL phù hợp với môi trường chạy APK. Không sử dụng localhost hoặc địa chỉ emulator làm địa chỉ production mặc định.

Kết quả cuối cùng: Todo App hoàn chỉnh, gọi Backend thật, có Authentication, CRUD, State Management, Database persistence và APK có thể cài đặt.

## 12. Lesson Prompt Format

Tạo sẵn 30 file Markdown tương ứng với 30 bài học.

Mỗi file phải chứa một prompt hoàn chỉnh mà tôi có thể copy và gửi cho một AI Agent trong session mới.

Không chỉ viết tiêu đề hoặc mô tả bài học.

Mỗi prompt phải độc lập và có đủ context cần thiết để Agent hiểu:

- Tên bài học.
- Branch hiện tại.
- Kiến thức tiên quyết.
- Kết quả đã có từ bài trước.
- Kiến thức mới cần học.
- File cần tạo hoặc chỉnh sửa.
- Feature cần triển khai.
- Yêu cầu comment tiếng Việt trong source code.
- So sánh với React Native/TypeScript.
- Phạm vi được phép chỉnh sửa.
- Expected Output.
- Acceptance Criteria.
- Lệnh để tôi tự chạy.
- Bài học tiếp theo.

Không yêu cầu Agent đọc lại toàn bộ 30 bài học trong mỗi session.

Agent chỉ cần đọc AGENTS.md, prompt hiện tại và source code liên quan.

Mỗi bài học phải đủ nhỏ để tôi có thể đọc hiểu code và chạy thử trong thời gian ngắn.

Các prompt phải sẵn sàng sử dụng, không chứa placeholder yêu cầu tôi tự bổ sung nội dung.

## 13. Speed Rules

Tôi muốn học SIÊU TỐC.

- Bài Dart đơn giản: mục tiêu 5–10 phút.
- Bài Flutter cơ bản: mục tiêu 10–15 phút.
- Bài tích hợp feature: mục tiêu 15–30 phút.
- Các bài Backend, Authentication, Architecture và Release có thể cần nhiều thời gian hơn.

Đây là mục tiêu thiết kế độ lớn bài học, không phải cam kết thời gian hoàn thành.

Không viết giải thích dài trong hội thoại nếu đã có comment trong source code.

Không tạo quiz dài.

Không bắt buộc tôi làm bài kiểm tra trước khi chuyển bài.

Không tạo tài liệu lý thuyết trùng lặp.

Không overengineering.

Không tự động chạy git status, git diff liên tục.

Không chạy test, analyze hoặc build thay tôi nếu chưa được yêu cầu.

Không tự động cài dependency.

Không tự động commit hoặc push.

Không sử dụng sub-agents cho các bài học nhỏ.

Không sửa source code ngoài phạm vi bài học.

Không triển khai trước các feature thuộc bài tiếp theo.

Ưu tiên source code ngắn, dễ hiểu, thực tế.

## 14. Agent Response After Coding

Sau mỗi bài học, Agent chỉ cần trả lời ngắn gọn theo format:

### Completed
Nội dung đã triển khai.

### Important Files
Những file tôi cần mở để đọc code và comment.

### Key Knowledge
3–5 kiến thức quan trọng nhất của bài học.

### Run It Yourself
Lệnh để tôi tự chạy và kiểm tra kết quả.

### Expected Result
Kết quả dự kiến khi chạy thành công.

### Git
Lệnh commit và push do tôi tự thực hiện.

### Next Lesson
Tên branch và đường dẫn prompt tiếp theo.

Không tuyên bố đã kiểm thử thành công nếu tôi chưa chạy hoặc chưa có bằng chứng kiểm thử.

## 15. FIRST EXECUTION — PREPARE ALL LESSONS

Bây giờ chỉ thực hiện công việc chuẩn bị giáo trình:

1. Đọc repository hiện tại ở phạm vi cần thiết.
2. Tạo AGENTS.md chứa toàn bộ quy tắc giảng dạy và coding.
3. Tạo README.md giới thiệu chương trình học.
4. Tạo ROADMAP.md gồm 30 lessons, branch name, mục tiêu và thứ tự học.
5. Tạo lessons/00-manual-setup.md.
6. Tạo đầy đủ 30 file Markdown chứa 30 prompt hoàn chỉnh.
7. Kiểm tra sự liên kết giữa các bài học.
8. Kiểm tra mỗi bài kế thừa kết quả bài trước.
9. Kiểm tra Backend cung cấp đủ endpoint cho các bài Flutter phía sau.
10. Đánh dấu những bài học MUST LEARN để tôi ưu tiên hoàn thành trong hôm nay.

Không khởi tạo Flutter Project.

Không khởi tạo Backend Project.

Không cài SDK.

Không cài dependency.

Không viết source code ứng dụng.

Không tự động tạo branch.

Không chạy Git commit hoặc push.

Không bắt đầu Lesson 01.

Chỉ chuẩn bị đầy đủ giáo trình và 30 prompt.

Sau khi hoàn thành, cho tôi biết đường dẫn file hướng dẫn setup và prompt đầu tiên.

START PREPARING.
