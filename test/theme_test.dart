import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:todo_app/auth/auth_controller.dart';
import 'package:todo_app/auth/session.dart';
import 'package:todo_app/core/preferences.dart';
import 'package:todo_app/main.dart';
import 'package:todo_app/stats/summary_screen.dart';

import 'fakes.dart';

void main() {
  test('Nhớ bảng và giao diện tối khi mở lại, bỏ qua giá trị hỏng', () async {
    SharedPreferences.setMockInitialValues({'dark': 'invalid'});
    final container = ProviderContainer.test();
    expect(container.read(preferencesProvider).dark, isFalse);
    await container
        .read(preferencesProvider.notifier)
        .change(board: true, dark: true);
    final reopened = ProviderContainer.test();
    reopened.read(preferencesProvider);
    await Future<void>.delayed(Duration.zero);
    expect(reopened.read(preferencesProvider), (dark: true, board: true));
  });
  testWidgets('Thống kê tối với chữ lớn, danh mục rỗng, làm mới khi lỗi', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 700);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 1.5;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    SharedPreferences.setMockInitialValues({'dark': true});
    var attempts = 0;
    final api = FakeApi((r) {
      if (r.path == '/users/me') {
        return (200, <String, dynamic>{'data': user});
      }
      if (r.path == '/categories') {
        return (
          200,
          <String, dynamic>{
            'data': [
              {'id': 'a', 'name': 'Học tập', 'color': '#7063eb'},
            ],
          },
        );
      }
      if (r.path == '/dashboard/summary') {
        if (++attempts == 1) return (503, <String, dynamic>{});
        return (
          200,
          <String, dynamic>{
            'data': {
              'total': 0,
              'done': 0,
              'inProgress': 0,
              'todo': 0,
              'overdue': 0,
            },
          },
        );
      }
      return (
        200,
        <String, dynamic>{
          'data': [],
          'meta': {'totalPages': 0},
        },
      );
    });
    final store = MemoryStore()
      ..saved = Credentials.fromJson(loginData()['data']);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          storeProvider.overrideWithValue(store),
          apiFactoryProvider.overrideWithValue(api.create),
        ],
        child: const TodartApp(),
      ),
    );
    await tester.pumpAndSettle();
    final context = tester.element(find.byType(Scaffold).first);
    expect(Theme.of(context).brightness, Brightness.dark);
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const SummaryScreen()),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Làm mới'));
    await tester.pumpAndSettle();
    expect(find.text('0% hoàn thành'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Không có danh mục'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(find.text('Học tập'), findsOneWidget);
    expect(find.text('0/0'), findsNWidgets(2));
    await tester.pumpWidget(const SizedBox());
    await tester.pumpAndSettle();
  });
}
