import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:todo_app/auth/auth_controller.dart';
import 'package:todo_app/auth/session.dart';
import 'package:todo_app/categories/category.dart';
import 'package:todo_app/core/api_client.dart';

import 'fakes.dart';

void main() {
  test(
    'Danh mục trùng báo lỗi, sửa riêng màu và xóa không gửi lệnh sửa việc',
    () async {
      final store = MemoryStore()
        ..saved = Credentials.fromJson(loginData()['data']);
      Json? category;
      final server = FakeApi((r) {
        if (r.path == '/users/me') {
          return (200, <String, dynamic>{'data': user});
        }
        if (r.path == '/categories' && r.method == 'GET') {
          return (
            200,
            <String, dynamic>{
              'data': [?category],
            },
          );
        }
        if (r.path == '/categories' && r.method == 'POST') {
          if (category != null) return (409, <String, dynamic>{});
          category = {'id': 'work', ...r.data as Json};
          return (201, <String, dynamic>{'data': category});
        }
        if (r.path != '/categories/work') fail('Unexpected request ${r.path}');
        if (r.method == 'DELETE') {
          category = null;
          return (
            200,
            <String, dynamic>{
              'data': {'id': 'work', 'detached': 2},
            },
          );
        }
        if (r.method == 'PATCH') {
          expect(r.data, {'color': '#e56d51'});
          category!.addAll(r.data);
        }
        return (200, <String, dynamic>{'data': category});
      });
      final scope = ProviderContainer.test(
        overrides: [
          storeProvider.overrideWithValue(store),
          apiFactoryProvider.overrideWithValue(server.create),
        ],
      );
      await scope.read(authProvider.future);
      scope.listen(categoriesProvider, (_, _) {});
      expect(await scope.read(categoriesProvider.future), isEmpty);
      final controller = scope.read(categoriesProvider.notifier);
      await controller.save(null, 'Học tập', '#7063eb');
      expect(
        (await scope.read(categoriesProvider.future)).single.name,
        'Học tập',
      );
      await expectLater(
        controller.save(null, 'Học tập', '#7063eb'),
        throwsA(isA<ApiError>().having((e) => e.status, 'status', 409)),
      );
      final current = await controller.get('work');
      await controller.save(current, current.name, '#e56d51');
      expect(
        (await scope.read(categoriesProvider.future)).single.color,
        '#e56d51',
      );
      expect(await controller.delete('work'), 2);
      expect(await scope.read(categoriesProvider.future), isEmpty);
      expect(server.requests.where((r) => r.method == 'DELETE').length, 1);
    },
  );
}
