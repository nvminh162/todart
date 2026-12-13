import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:todo_app/auth/login_screen.dart';
import 'package:todo_app/core/api_client.dart';

void main() {
  // Interceptor chặn request trước khi mở socket, tương tự mock adapter của Axios.
  late Dio dio;
  setUp(() {
    dio = Dio();
  });
  tearDown(() => dio.close(force: true));

  test('Từ chối cấu hình sai trước khi gửi request', () async {
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (request, handler) => fail('URL sai vẫn gửi request'),
      ),
    );
    for (final url in [
      '',
      'https://bad host/api/v1',
      'https://example.com/api',
      'https://example.com/api/v1?key=1',
      'http://example.com/api/v1',
      'http://127.0.0.10:3000/api/v1',
    ]) {
      final client = ApiClient(baseUrl: url, dio: dio);
      expect(await client.checkHealth(), HealthStatus.invalidConfig);
    }
  });

  test('Phân biệt mất mạng, hết thời gian và máy chủ trả lỗi', () async {
    final client = ApiClient(baseUrl: 'http://127.0.0.1:3000/api/v1', dio: dio);
    for (final entry in {
      DioExceptionType.connectionError: HealthStatus.offline,
      DioExceptionType.receiveTimeout: HealthStatus.timeout,
      DioExceptionType.badResponse: HealthStatus.serverError,
    }.entries) {
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (request, handler) => handler.reject(
            DioException(requestOptions: request, type: entry.key),
          ),
        ),
      );
      expect(await client.checkHealth(), entry.value);
      dio.interceptors.clear();
    }
  });

  testWidgets('Chỉ gọi khi nhấn, giữ /api/v1 và thử lại được', (tester) async {
    final client = ApiClient(baseUrl: 'https://example.com/api/v1/', dio: dio);
    final requests = <RequestOptions>[];
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (request, handler) {
          requests.add(request);
          // Lần đầu HTTP 200 nhưng thiếu data, lần sau đúng hợp đồng Todart.
          handler.resolve(
            Response(
              requestOptions: request,
              statusCode: 200,
              data: requests.length == 1
                  ? {'status': 'ok'}
                  : {
                      'data': {'status': 'ok'},
                    },
            ),
          );
        },
      ),
    );

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(home: LoginScreen(apiClient: client)),
      ),
    );
    await tester.pumpAndSettle();
    expect(requests, isEmpty);

    await tester.ensureVisible(find.text('Kiểm tra kết nối'));
    await tester.tap(find.text('Kiểm tra kết nối'));
    await tester.pumpAndSettle();
    expect(requests.single.method, 'GET');
    expect(requests.single.uri.toString(), 'https://example.com/api/v1/health');
    expect(find.textContaining('Máy chủ trả về lỗi'), findsOneWidget);

    await tester.tap(find.text('Thử lại kết nối'));
    await tester.pumpAndSettle();
    expect(requests, hasLength(2));
    expect(find.text('Kết nối thành công'), findsOneWidget);
  });
}
