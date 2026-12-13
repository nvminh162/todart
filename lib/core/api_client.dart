import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import 'config/app_config.dart';

// Widget nhận kết quả có kiểu rõ ràng, không cần xử lý JSON hay lỗi của Dio.
enum HealthStatus { ok, invalidConfig, offline, timeout, serverError }

class ApiClient {
  // BaseOptions giống axios.create(). Test có thể truyền Dio giả vào đây.
  ApiClient({String baseUrl = AppConfig.apiBaseUrl, Dio? dio})
    : _dio = dio ?? Dio() {
    _dio.options = BaseOptions(
      baseUrl: _validateBaseUrl(baseUrl),
      connectTimeout: const Duration(seconds: 8),
      sendTimeout: const Duration(seconds: 8),
      receiveTimeout: const Duration(seconds: 15),
      followRedirects: false,
    );
  }

  final Dio _dio;

  // Kiểm tra trước khi cấu hình Dio để URL sai không làm hỏng màn hình.
  // HTTP chỉ dùng với loopback của Galaxy qua adb reverse trong bản debug.
  static String _validateBaseUrl(String value) {
    final uri = Uri.tryParse(value.trim());
    if (uri == null ||
        uri.host.isEmpty ||
        uri.host.contains('%') ||
        uri.userInfo.isNotEmpty ||
        uri.hasQuery ||
        uri.hasFragment ||
        uri.port < 1 ||
        uri.port > 65535 ||
        (uri.path != '/api/v1' && uri.path != '/api/v1/')) {
      return '';
    }
    final local = kDebugMode && uri.scheme == 'http' && uri.host == '127.0.0.1';
    if (uri.scheme != 'https' && !local) return '';
    return '${uri.origin}/api/v1';
  }

  // Future<HealthStatus> tương tự Promise<HealthStatus> trong TypeScript.
  Future<HealthStatus> checkHealth() async {
    if (_dio.options.baseUrl.isEmpty) return HealthStatus.invalidConfig;

    try {
      // Dio nối /health vào baseUrl có sẵn /api/v1. await nhường luồng cho UI.
      final response = await _dio.get<Object?>('/health');
      // Pattern matching kiểm tra cả cấu trúc lẫn giá trị, tránh ép kiểu mù.
      if (response.data case {'data': {'status': 'ok'}}) {
        return HealthStatus.ok;
      }
      return HealthStatus.serverError;
    } on DioException catch (error) {
      return switch (error.type) {
        DioExceptionType.connectionTimeout ||
        DioExceptionType.sendTimeout ||
        DioExceptionType.transformTimeout ||
        DioExceptionType.receiveTimeout => HealthStatus.timeout,
        DioExceptionType.connectionError => HealthStatus.offline,
        _ => HealthStatus.serverError,
      };
    }
  }

  void close() => _dio.close(force: true);
}
