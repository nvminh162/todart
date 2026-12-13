import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:todo_app/auth/auth_controller.dart';
import 'package:todo_app/main.dart';

import 'fakes.dart';

Future<void> openLogin(WidgetTester tester) async {
  SharedPreferences.setMockInitialValues({});
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        storeProvider.overrideWithValue(MemoryStore()),
        apiFactoryProvider.overrideWithValue(
          FakeApi((_) => (401, <String, dynamic>{})).create,
        ),
      ],
      child: const TodartApp(),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Bấm Google, hủy rồi thử lại mà không cần nhập mật khẩu', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    var canceled = true;
    final api = FakeApi((request) {
      if (request.path == '/auth/google') return (200, loginData());
      if (request.path == '/categories') {
        return (200, <String, dynamic>{'data': []});
      }
      if (request.path.startsWith('/tasks?')) {
        return (
          200,
          <String, dynamic>{
            'data': [],
            'meta': {'totalPages': 0},
          },
        );
      }
      fail('Unexpected request ${request.path}');
    });
    // Giả lập bộ chọn tài khoản của Android. Vẫn chạy logic đổi ID token của app.
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          storeProvider.overrideWithValue(MemoryStore()),
          apiFactoryProvider.overrideWithValue(api.create),
          googleTokenProvider.overrideWithValue(
            () async => canceled ? null : 'fake-id',
          ),
        ],
        child: const TodartApp(),
      ),
    );
    await tester.pumpAndSettle();
    final button = find.text('Tiếp tục với Google');
    await tester.ensureVisible(button);
    await tester.tap(button);
    await tester.pumpAndSettle();
    expect(button, findsOneWidget);
    expect(api.requests, isEmpty);

    canceled = false;
    await tester.tap(button);
    await tester.pumpAndSettle();
    expect(api.requests.first.method, 'POST');
    expect(api.requests.first.uri.path, '/api/v1/auth/google');
    expect(api.requests.first.data, {'idToken': 'fake-id'});
    expect(find.text('Tất cả công việc'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await tester.pumpAndSettle();
  });

  testWidgets('Kiểm tra email, mật khẩu trước khi gọi đăng nhập', (
    tester,
  ) async {
    await openLogin(tester);
    expect(find.text('Chào mừng trở lại'), findsOneWidget);
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.first, 'minh.example.com');
    await tester.testTextInput.receiveAction(TextInputAction.next);
    await tester.pump();
    expect(
      tester
          .widget<EditableText>(find.byType(EditableText).last)
          .focusNode
          .hasFocus,
      isTrue,
    );
    await tester.enterText(fields.last, '1234567');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(find.text('Email không đúng định dạng'), findsOneWidget);
    expect(find.textContaining('8 đến 128'), findsOneWidget);
    await tester.enterText(fields.first, '  minh@example.com  ');
    await tester.enterText(fields.last, '1234567 ');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(find.text('minh@example.com'), findsOneWidget);
    expect(find.text('Email hoặc mật khẩu chưa đúng.'), findsOneWidget);
    await tester.enterText(fields.last, 'a' * 129);
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(find.textContaining('8 đến 128'), findsOneWidget);
    await tester.enterText(fields.last, 'a' * 128);
    await tester.pumpAndSettle();
    expect(find.textContaining('8 đến 128'), findsNothing);
  });

  testWidgets('Chuyển đăng ký giữ email và dọn lỗi', (tester) async {
    await openLogin(tester);
    await tester.enterText(find.byType(TextFormField).first, 'an@example.com');
    await tester.ensureVisible(find.text('Đăng ký ngay'));
    await tester.tap(find.text('Đăng ký ngay'));
    await tester.pumpAndSettle();
    expect(find.text('an@example.com'), findsOneWidget);
    expect(find.text('Tên hiển thị'), findsOneWidget);
  });

  testWidgets('Hiện rồi ẩn mật khẩu vẫn giữ nội dung', (tester) async {
    await openLogin(tester);

    // Đọc lại EditableText sau mỗi lần pump để kiểm tra cả chữ và chế độ che.
    EditableText password() =>
        tester.widget<EditableText>(find.byType(EditableText).last);

    expect(password().obscureText, isTrue);
    await tester.enterText(find.byType(TextFormField).last, 'Todart123');

    await tester.ensureVisible(find.byTooltip('Hiện mật khẩu'));
    await tester.tap(find.byTooltip('Hiện mật khẩu'));
    await tester.pump();
    expect(password().obscureText, isFalse);
    expect(password().controller.text, 'Todart123');

    await tester.tap(find.byTooltip('Ẩn mật khẩu'));
    await tester.pump();
    expect(password().obscureText, isTrue);
    expect(password().controller.text, 'Todart123');
  });

  testWidgets('Vẫn cuộn tới nút hiện mật khẩu khi mở bàn phím', (tester) async {
    // Giả lập vùng bàn phím che phần dưới màn hình điện thoại.
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(360, 640);
    tester.view.viewInsets = const FakeViewPadding(bottom: 340);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetViewInsets);

    await openLogin(tester);
    final toggle = find.byTooltip('Hiện mật khẩu');
    await tester.ensureVisible(toggle);
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(toggle.hitTestable(), findsOneWidget);
  });
}
