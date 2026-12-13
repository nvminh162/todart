import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../core/config/app_config.dart';
import 'session.dart';

// Tương tự SecureStore của Expo. Tách khóa theo API để không gửi JWT dev sang prod.
class SessionStore {
  static const _storage = FlutterSecureStorage();
  static const _key = 'todart.session.${AppConfig.apiBaseUrl}';

  Future<Credentials?> read() async {
    final raw = await _storage.read(key: _key);
    if (raw == null) return null;
    try {
      return Credentials.fromJson(jsonDecode(raw));
    } on FormatException {
      await clear();
    } on TypeError {
      await clear();
    }
    return null;
  }

  Future<void> save(Credentials data) =>
      _storage.write(key: _key, value: jsonEncode(data.toJson()));

  Future<void> clear() => _storage.delete(key: _key);
}
