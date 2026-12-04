import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:movixapp/core/network/retry_interceptor.dart';

class FakeHttpClientAdapter implements HttpClientAdapter {
  FakeHttpClientAdapter(this.statusCodes);

  final List<int> statusCodes;
  int requestCount = 0;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final index = requestCount++;
    final statusCode = statusCodes[index];

    return ResponseBody.fromString(
      '{"status": $statusCode}',
      statusCode,
      headers: {
        Headers.contentTypeHeader: ['application/json'],
        if (statusCode == 429) 'retry-after': ['0'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  group('RetryInterceptor', () {
    late Dio dio;
    late FakeHttpClientAdapter adapter;

    setUp(() {
      adapter = FakeHttpClientAdapter([500, 200]);

      dio = Dio(BaseOptions(baseUrl: 'https://example.com'));

      dio.httpClientAdapter = adapter;
      dio.interceptors.add(RetryInterceptor(dio));
    });

    tearDown(() {
      dio.close(force: true);
    });

    test('should retry GET request when server returns 500', () async {
      final response = await dio.get('/test');

      expect(response.statusCode, 200);
      expect(adapter.requestCount, 2);
    });

    test('should retry GET request when server returns 429', () async {
      adapter = FakeHttpClientAdapter([429, 200]);
      dio.httpClientAdapter = adapter;

      final response = await dio.get('/test');

      expect(response.statusCode, 200);
      expect(adapter.requestCount, 2);
    });

    test('should not retry POST request when server returns 500', () async {
      adapter = FakeHttpClientAdapter([500, 200]);
      dio.httpClientAdapter = adapter;

      await expectLater(dio.post('/test'), throwsA(isA<DioException>()));

      expect(adapter.requestCount, 1);
    });

    test('should not retry GET request when server returns 400', () async {
      adapter = FakeHttpClientAdapter([400, 200]);
      dio.httpClientAdapter = adapter;

      await expectLater(dio.get('/test'), throwsA(isA<DioException>()));

      expect(adapter.requestCount, 1);
    });

    test('should stop retrying when maxRetries is zero', () async {
      dio.interceptors.clear();
      dio.interceptors.add(RetryInterceptor(dio, maxRetries: 0));

      adapter = FakeHttpClientAdapter([500, 200]);
      dio.httpClientAdapter = adapter;

      await expectLater(dio.get('/test'), throwsA(isA<DioException>()));

      expect(adapter.requestCount, 1);
    });
  });
}
