import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:todo_app/auth/auth_controller.dart';
import 'package:todo_app/core/api_client.dart';
import 'package:todo_app/main.dart';
import 'package:todo_app/tasks/task_editor.dart';

import 'fakes.dart';

void main() {
  testWidgets(
    'Galaxy hẹp, đăng nhập, tạo, hoàn thành, xem bảng và đổi tài khoản',
    (tester) async {
      tester.view.physicalSize = const Size(360, 760);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      SharedPreferences.setMockInitialValues({'dark': true});
      final store = MemoryStore();
      Json? task;
      final api = FakeApi((r) {
        if (r.path == '/auth/login') {
          final name = r.data['email'].toString().split('@').first;
          final response = loginData(name);
          response['data']['user'] = {...user, 'id': name, 'name': name};
          return (200, response);
        }
        final owner = r.headers['Authorization'] == 'Bearer alice';
        if (r.path == '/categories') {
          return (200, <String, dynamic>{'data': []});
        }
        if (r.path == '/auth/logout') {
          return (200, <String, dynamic>{'data': {}});
        }
        if (r.path.startsWith('/tasks?')) {
          return (
            200,
            <String, dynamic>{
              'data': [if (owner && task != null) task],
              'meta': {'totalPages': 1},
            },
          );
        }
        if (r.method == 'POST' && r.path == '/tasks') {
          task = {
            'id': 'a',
            'userId': 'alice',
            ...r.data as Json,
            'createdAt': '2026-01-01T00:00:00Z',
            'updatedAt': '2026-01-01T00:00:00Z',
          };
          return (201, <String, dynamic>{'data': task});
        }
        if (r.path == '/tasks/a/status') {
          task!['status'] = r.data['status'];
          return (200, <String, dynamic>{'data': task});
        }
        if (r.path == '/tasks/a' && r.method == 'GET') {
          return (200, <String, dynamic>{'data': task});
        }
        if (r.path == '/tasks/a' && r.method == 'PATCH') {
          task!.addAll(r.data);
          return (200, <String, dynamic>{'data': task});
        }
        fail('Unexpected request ${r.path}');
      });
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
      Future<void> tap(Finder finder) async {
        await tester.ensureVisible(finder);
        await tester.pumpAndSettle();
        await tester.tap(finder);
        await tester.pumpAndSettle();
      }

      Future<void> login(String name) async {
        final fields = find.byType(TextFormField);
        await tester.enterText(fields.first, '$name@example.com');
        await tester.enterText(fields.last, '12345678');
        await tester.testTextInput.receiveAction(TextInputAction.done);
        await tester.pumpAndSettle();
      }

      await login('alice');
      expect(find.text('Danh sách đang trống'), findsOneWidget);
      await tap(find.byTooltip('Thêm công việc'));
      await tap(find.text('Lưu'));
      expect(find.text('Nhập từ 1 đến 160 ký tự'), findsOneWidget);
      await tester.enterText(
        find
            .descendant(
              of: find.byType(TaskEditor),
              matching: find.byType(TextFormField),
            )
            .first,
        '  Học Dart  ',
      );
      await tap(find.text('Lưu'));
      expect(find.text('Học Dart'), findsOneWidget);
      await tap(find.byTooltip('Hoàn thành công việc'));
      expect(task!['status'], 'done');
      await tap(find.byTooltip('Đánh dấu'));
      expect(task!['starred'], isTrue);
      await tap(find.text('Học Dart'));
      await tap(find.text('Xóa'));
      await tap(find.text('Hủy'));
      expect(api.requests.any((r) => r.method == 'DELETE'), isFalse);
      await tap(find.byTooltip('Đóng'));
      await tap(find.byTooltip('Bảng'));
      expect(find.byTooltip('Mở lại'), findsOneWidget);
      await tap(find.byTooltip('Hồ sơ của bạn'));
      await tap(find.text('Đăng xuất'));
      expect(store.saved, isNull);
      expect(find.text('Chào mừng trở lại'), findsOneWidget);
      await login('bob');
      await tap(find.byTooltip('Danh sách'));
      expect(find.text('Học Dart'), findsNothing);
      expect(find.text('Danh sách đang trống'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
      await tester.pumpAndSettle();
    },
  );
}
