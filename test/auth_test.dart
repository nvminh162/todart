import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:todo_app/auth/auth_controller.dart';
import 'package:todo_app/auth/session.dart';
import 'package:todo_app/core/api_client.dart';

import 'fakes.dart';

void main() {
  late MemoryStore store;
  setUp(() {
    store = MemoryStore();
  });
  ProviderContainer scope(FakeApi api) => ProviderContainer.test(
    overrides: [
      storeProvider.overrideWithValue(store),
      apiFactoryProvider.overrideWithValue(api.create),
      googleTokenProvider.overrideWithValue(() async => 'fake-id'),
    ],
  );

  test('Sửa hồ sơ và xóa bio giữ nguyên phiên', () async {
    final api = FakeApi(
      (r) => r.path == '/auth/login'
          ? (200, loginData())
          : (
              200,
              <String, dynamic>{
                'data': {...user, 'name': 'Lan'},
              },
            ),
    );
    final container = scope(api);
    await container.read(authProvider.future);
    final auth = container.read(authProvider.notifier);
    await auth.signIn(email: 'an@example.com', password: '12345678');
    await auth.updateProfile('Lan', null);
    expect(api.requests.last.method, 'PATCH');
    expect(api.requests.last.data, {'name': 'Lan', 'bio': null});
    expect(container.read(authProvider).value?.user.name, 'Lan');
  });

  test('Bỏ phiên hết hạn mà không gọi mạng', () async {
    store.saved = Credentials.fromJson({
      'accessToken': 'old',
      'expiresAt': '2020-01-01T00:00:00Z',
    });
    final api = FakeApi((_) => fail('Unexpected request'));
    expect(await scope(api).read(authProvider.future), isNull);
    expect(store.saved, isNull);
  });

  test('Khôi phục phiên giữ token khi mất mạng và bỏ khi bị từ chối', () async {
    store.saved = Credentials.fromJson(loginData()['data']);
    final api = FakeApi((r) => (503, <String, dynamic>{}));
    await expectLater(
      scope(api).read(authProvider.future),
      throwsA(isA<ApiError>()),
    );
    expect(store.saved, isNotNull);
    expect(api.requests.single.headers['Authorization'], 'Bearer test-only');
    final rejected = FakeApi((r) => (401, <String, dynamic>{}));
    expect(await scope(rejected).read(authProvider.future), isNull);
    expect(store.saved, isNull);
  });

  test(
    'Google chỉ gửi idToken, đăng xuất dọn phiên cả khi server lỗi',
    () async {
      final api = FakeApi(
        (r) => r.path == '/auth/google'
            ? (200, loginData())
            : (503, <String, dynamic>{}),
      );
      final container = scope(api);
      await container.read(authProvider.future);
      final controller = container.read(authProvider.notifier);
      await controller.google();
      expect(api.requests.single.data, {'idToken': 'fake-id'});
      expect(api.requests.single.headers.containsKey('Authorization'), isFalse);
      expect(container.read(authProvider).value?.user.email, user['email']);
      await controller.logout();
      expect(api.requests.last.headers['Authorization'], 'Bearer test-only');
      expect(store.saved, isNull);
      expect(controller.notice, isNotNull);
      expect(container.read(authProvider).value, isNull);
    },
  );

  test('Đăng ký chỉ tạo một phiên, hai lỗi 401 hủy phiên một lần', () async {
    final api = FakeApi(
      (r) => r.path == '/auth/register'
          ? (200, loginData())
          : (401, <String, dynamic>{}),
    );
    final container = scope(api);
    await container.read(authProvider.future);
    final controller = container.read(authProvider.notifier);
    await controller.signIn(
      email: ' an@example.com ',
      password: '1234567 ',
      name: ' An ',
    );
    expect(api.requests.single.data, {
      'email': 'an@example.com',
      'password': '1234567 ',
      'name': 'An',
    });
    await Future.wait([
      for (var i = 0; i < 2; i++)
        expectLater(controller.api.request('/tasks'), throwsA(isA<ApiError>())),
    ]);
    await Future<void>.delayed(Duration.zero);
    expect(store.saved, isNull);
    expect(container.read(authProvider).value, isNull);
  });
}
