import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../core/api_client.dart';
import '../core/config/app_config.dart';
import 'session.dart';
import 'session_store.dart';

// Riverpod cho phép thay các phụ thuộc này bằng bản giả trong test.
final storeProvider = Provider((ref) => SessionStore());
final apiFactoryProvider = Provider(
  (ref) =>
      () => ApiClient(),
);
final googleTokenProvider = Provider((ref) {
  Future<void>? initialization;
  return () async {
    if (AppConfig.googleWebClientId.isEmpty) {
      throw const ApiError(
        'Thiếu GOOGLE_WEB_CLIENT_ID. Hãy kiểm tra file cấu hình.',
      );
    }
    final google = GoogleSignIn.instance;
    try {
      // SDK cần khởi tạo một lần với Web Client ID cùng audience với backend.
      await (initialization ??= google.initialize(
        serverClientId: AppConfig.googleWebClientId,
      ));
      final account = await google.authenticate();
      final token = account.authentication.idToken;
      if (token == null) throw const ApiError('Google chưa cấp ID token.');
      return token;
    } on GoogleSignInException catch (error) {
      if (error.code == GoogleSignInExceptionCode.canceled) return null;
      throw const ApiError(
        'Không đăng nhập được Google. Kiểm tra dịch vụ Google và SHA-1.',
      );
    }
  };
});

final authProvider = AsyncNotifierProvider<AuthController, Session?>(
  AuthController.new,
  retry: (_, _) => null,
);

class AuthController extends AsyncNotifier<Session?> {
  late ApiClient api;
  late SessionStore _store;
  Timer? _expiry;
  bool _leaving = false;
  String? notice;

  // Khôi phục khi mở app. Lỗi mạng giữ token để người dùng chủ động thử lại.
  @override
  Future<Session?> build() async {
    _store = ref.read(storeProvider);
    api = ref.read(apiFactoryProvider)();
    ref.onDispose(() {
      _expiry?.cancel();
      api.close();
    });
    final saved = await _store.read();
    if (saved == null || !ref.mounted) return null;
    if (!saved.expiresAt.isAfter(DateTime.now()) || saved.token.isEmpty) {
      await _store.clear();
      return null;
    }
    api.requireConfig();
    _authorize(saved);
    try {
      final response = await api.request('/users/me');
      if (!ref.mounted) return null;
      if (!saved.expiresAt.isAfter(DateTime.now())) {
        await _forget();
        return null;
      }
      return Session(saved, Profile.fromJson(response['data']));
    } on ApiError catch (error) {
      if (error.status != 401) rethrow;
      await _forget();
      return null;
    }
  }

  void _authorize(Credentials credentials) {
    final token = credentials.token;
    // Kiểm tra đúng phiên trước khi xử lý 401 đến muộn hoặc nhiều 401 cùng lúc.
    void expire() {
      if (ref.mounted && state.value?.credentials.token == token) {
        unawaited(logout(expired: true));
      }
    }

    api.authorize(token, onExpired: expire);
    _expiry?.cancel();
    _expiry = Timer(credentials.expiresAt.difference(DateTime.now()), expire);
  }

  Future<void> signIn({
    required String email,
    required String password,
    String? name,
  }) => _login(name == null ? '/auth/login' : '/auth/register', {
    'email': email.trim(),
    'password': password,
    if (name != null) 'name': name.trim(),
  });

  Future<void> google() async {
    final token = await ref.read(googleTokenProvider)();
    if (token != null && ref.mounted) {
      await _login('/auth/google', {'idToken': token});
    }
  }

  // Cả ba cách đăng nhập đều trả phiên Todart, không lưu mật khẩu hay token Google.
  Future<void> _login(String path, Json body) async {
    final result = await api.request(path, method: 'POST', body: body);
    if (!ref.mounted) return;
    final Json data = result['data'];
    final credentials = Credentials.fromJson(data);
    final user = Profile.fromJson(data['user']);
    await _store.save(credentials);
    if (!ref.mounted) return;
    notice = null;
    _authorize(credentials);
    state = AsyncData(Session(credentials, user));
  }

  Future<void> updateProfile(String name, String? bio) async {
    final current = state.requireValue!;
    final result = await api.request(
      '/users/me',
      method: 'PATCH',
      body: {'name': name, 'bio': bio},
    );
    if (ref.mounted && state.value == current && !_leaving) {
      state = AsyncData(
        Session(current.credentials, Profile.fromJson(result['data'])),
      );
    }
  }

  Future<void> _forget() async {
    _expiry?.cancel();
    api.close();
    api = ref.read(apiFactoryProvider)();
    try {
      await _store.clear();
    } catch (_) {
      notice = 'Không xóa được phiên trên máy. Hãy xóa dữ liệu ứng dụng.';
    }
  }

  Future<void> logout({bool expired = false}) async {
    if (_leaving || state.value == null) return;
    _leaving = true;
    notice = expired ? 'Phiên đã hết hạn. Vui lòng đăng nhập lại.' : null;
    try {
      if (!expired) await api.request('/auth/logout', method: 'POST');
    } catch (_) {
      notice =
          'Đã thoát trên máy. Chưa xác nhận được việc hủy phiên trên máy chủ.';
    } finally {
      if (ref.mounted) await _forget();
      if (ref.mounted) state = const AsyncData(null);
      _leaving = false;
    }
  }
}
