import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:todo_app/main.dart';

void main() {
  testWidgets('Hiện màn hình đăng nhập Todart', (tester) async {
    await tester.pumpWidget(const TodartApp());

    expect(find.text('Todart'), findsOneWidget);
    expect(find.text('Chào mừng trở lại'), findsOneWidget);
    expect(find.text('Email'), findsOneWidget);
    expect(find.text('Mật khẩu'), findsOneWidget);
    expect(find.byType(TextFormField), findsNWidgets(2));
    expect(find.text('Kiểm tra thông tin'), findsOneWidget);
    expect(find.text('Thông tin hợp lệ'), findsNothing);
  });

  testWidgets('Next chuyển ô, sửa đúng thì hết lỗi ở từng ô', (tester) async {
    await tester.pumpWidget(const TodartApp());
    final email = find.byType(TextFormField).first;
    final password = find.byType(TextFormField).last;
    final emailError = find.text('Email không đúng định dạng');
    final passwordError = find.text('Mật khẩu phải có từ 8 đến 128 ký tự');

    await tester.enterText(email, 'minh.example.com');
    await tester.testTextInput.receiveAction(TextInputAction.next);
    await tester.pump();
    final input = tester.widget<EditableText>(find.byType(EditableText).last);
    expect(input.focusNode.hasFocus, isTrue);

    await tester.enterText(password, '1234567');
    await tester.tap(find.text('Kiểm tra thông tin'));
    await tester.pumpAndSettle();
    expect(find.descendant(of: email, matching: emailError), findsOneWidget);
    expect(
      find.descendant(of: password, matching: passwordError),
      findsOneWidget,
    );
    expect(find.text('Thông tin hợp lệ'), findsNothing);

    await tester.enterText(email, '  minh@example.com  ');
    await tester.pumpAndSettle();
    expect(emailError, findsNothing);
    expect(passwordError, findsOneWidget);

    // Khoảng trắng cuối là ký tự thứ 8 của mật khẩu, chỉ email được trim.
    await tester.enterText(password, '1234567 ');
    await tester.pumpAndSettle();
    expect(passwordError, findsNothing);
    await tester.tap(find.text('Kiểm tra thông tin'));
    await tester.pumpAndSettle();
    expect(find.text('minh@example.com'), findsOneWidget);
    expect(find.text('Thông tin hợp lệ'), findsOneWidget);
  });

  testWidgets('Chấp nhận 128 ký tự, bỏ thông báo hợp lệ khi sửa', (tester) async {
    await tester.pumpWidget(const TodartApp());
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.first, 'minh@example.com');
    await tester.enterText(fields.last, 'a' * 128);
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(find.text('Thông tin hợp lệ'), findsOneWidget);

    await tester.enterText(fields.last, 'a' * 129);
    await tester.pump();
    expect(find.text('Thông tin hợp lệ'), findsNothing);
    await tester.tap(find.text('Kiểm tra thông tin'));
    await tester.pumpAndSettle();
    expect(find.text('Mật khẩu phải có từ 8 đến 128 ký tự'), findsOneWidget);
  });

  testWidgets('Hiện rồi ẩn mật khẩu vẫn giữ nội dung', (tester) async {
    await tester.pumpWidget(const TodartApp());

    // Đọc lại EditableText sau mỗi lần pump để kiểm tra cả chữ và chế độ che.
    EditableText password() => tester.widget<EditableText>(
      find.byType(EditableText).last,
    );

    expect(password().obscureText, isTrue);
    await tester.enterText(find.byType(TextFormField).last, 'Todart123');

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

    await tester.pumpWidget(const TodartApp());
    final toggle = find.byTooltip('Hiện mật khẩu');
    await tester.ensureVisible(toggle);
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(toggle.hitTestable(), findsOneWidget);
  });
}
