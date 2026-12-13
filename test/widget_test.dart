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
    expect(find.byType(TextField), findsNWidgets(2));
  });

  testWidgets('Hiện rồi ẩn mật khẩu vẫn giữ nội dung', (tester) async {
    await tester.pumpWidget(const TodartApp());

    // Đọc lại EditableText sau mỗi lần pump để kiểm tra cả chữ và chế độ che.
    EditableText password() => tester.widget<EditableText>(
      find.byType(EditableText).last,
    );

    expect(password().obscureText, isTrue);
    await tester.enterText(find.byType(TextField).last, 'Todart123');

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
