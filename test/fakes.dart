import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:todo_app/auth/session.dart';
import 'package:todo_app/auth/session_store.dart';
import 'package:todo_app/core/api_client.dart';

class MemoryStore implements SessionStore {
  Credentials? saved;
  @override
  Future<void> clear() async => saved = null;
  @override
  Future<Credentials?> read() async => saved;
  @override
  Future<void> save(Credentials data) async => saved = data;
}

// Thay tầng vận chuyển để vẫn đi qua interceptor và bộ giải mã JSON thật.
class FakeApi implements HttpClientAdapter {
  FakeApi(this.reply);
  final FutureOr<(int, Json)> Function(RequestOptions request) reply;
  final requests = <RequestOptions>[];

  ApiClient create() => ApiClient(
    baseUrl: 'https://example.com/api/v1',
    dio: Dio()..httpClientAdapter = this,
  );

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    final (code, body) = await reply(options);
    return ResponseBody.fromString(
      jsonEncode(body),
      code,
      headers: {
        'content-type': ['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

const user = {
  'id': 'alice',
  'name': 'An',
  'email': 'an@example.com',
  'bio': null,
};
Json loginData([String token = 'test-only']) => {
  'data': {
    'user': user,
    'accessToken': token,
    'expiresAt': DateTime.now()
        .add(const Duration(days: 1))
        .toUtc()
        .toIso8601String(),
  },
};
