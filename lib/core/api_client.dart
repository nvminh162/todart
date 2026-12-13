import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import 'config/app_config.dart';

// Widget nhận kết quả có kiểu rõ ràng, không cần xử lý JSON hay lỗi của Dio.
enum HealthStatus { ok, invalidConfig, offline, timeout, serverError }

typedef Json = Map<String, dynamic>;

class ApiError implements Exception {
  const ApiError(this.message, [this.status]);
  final String message;
  final int? status;
}

// Không hiện lỗi Dio thô vì request có thể chứa thông tin đăng nhập.
String messageOf(Object error) => error is ApiError
    ? error.message
    : 'Không thể xử lý dữ liệu. Vui lòng thử lại.';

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
    if (kReleaseMode && uri.host != 'todart-alpha.vercel.app') return '';
    return '${uri.origin}/api/v1';
  }

  // Mỗi phiên có một client riêng. Như Axios interceptor, chỉ gắn token
  // vào request đến đúng API và không chuyển tiếp qua redirect.
  void authorize(String token, {void Function()? onExpired}) {
    final origin = Uri.parse(_dio.options.baseUrl).origin;
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          if (options.uri.origin == origin &&
              options.uri.path.startsWith('/api/v1/')) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
        onError: (error, handler) {
          if (error.response?.statusCode == 401 &&
              error.requestOptions.headers['Authorization'] ==
                  'Bearer $token') {
            onExpired?.call();
          }
          handler.next(error);
        },
      ),
    );
  }

  void requireConfig() {
    if (_dio.options.baseUrl.isEmpty) {
      throw const ApiError('Kiểm tra API_BASE_URL và chạy lại ứng dụng.');
    }
  }

  // Giữ cả meta cho phân trang. Các endpoint còn lại chỉ đọc data.
  Future<Json> request(String path, {String method = 'GET', Json? body}) async {
    requireConfig();
    try {
      final response = await _dio.request<Object?>(
        path,
        data: body,
        options: Options(method: method),
      );
      if (response.data case final Json json when json.containsKey('data')) {
        return json;
      }
      throw const ApiError('Phản hồi máy chủ không hợp lệ.');
    } on DioException catch (error) {
      final status = error.response?.statusCode;
      final message = switch (status) {
        400 => 'Vui lòng kiểm tra lại dữ liệu đã nhập.',
        401 when path == '/auth/login' => 'Email hoặc mật khẩu chưa đúng.',
        401 when path == '/auth/google' =>
          'Google chưa xác thực được tài khoản.',
        401 => 'Phiên đăng nhập đã hết hạn.',
        404 => 'Dữ liệu không còn tồn tại. Hãy tải lại.',
        409 when path == '/auth/google' =>
          'Email đã đăng ký bằng mật khẩu. Hãy dùng cách đó.',
        409 when path == '/auth/register' => 'Email đã được sử dụng.',
        409 => 'Tên danh mục đã được sử dụng.',
        429 => 'Đã thử quá nhiều lần. Vui lòng chờ vài phút.',
        null => 'Không kết nối được. Kiểm tra mạng và thử lại.',
        _ => 'Máy chủ gặp lỗi. Vui lòng thử lại.',
      };
      throw ApiError(message, status);
    }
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
