import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:movixapp/core/network/loggin_interceptor.dart';

class FakeHttpClientAdapter implements HttpClientAdapter {
  FakeHttpClientAdapter({
    this.statusCode = 200,
    this.responseBody = '{"success": true}',
  });

  final int statusCode;
  final String responseBody;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    return ResponseBody.fromString(
      responseBody,
      statusCode,
      headers: {
        Headers.contentTypeHeader: ['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  group('LoggingInterceptor', () {
    late List<String> logs;
    late DebugPrintCallback originalDebugPrint;

    setUp(() {
      logs = [];
      originalDebugPrint = debugPrint;

      debugPrint = (String? message, {int? wrapWidth}) {
        if (message != null) {
          logs.add(message);
        }
      };
    });

    tearDown(() {
      debugPrint = originalDebugPrint;
    });

    String output() => logs.join('\n');

    Dio createDio({
      int statusCode = 200,
      String responseBody = '{"success": true}',
    }) {
      final dio = Dio(BaseOptions(baseUrl: 'https://example.com'));

      dio.httpClientAdapter = FakeHttpClientAdapter(
        statusCode: statusCode,
        responseBody: responseBody,
      );

      dio.interceptors.add(LoggingInterceptor());

      return dio;
    }

    test('should hide sensitive fields in nested request body', () async {
      final dio = createDio();

      await dio.post(
        '/test',
        data: {
          'username': 'test_user',
          'password': 'secret_password',
          'token': 'secret_token',
          'email': 'test@example.com',
          'profile': {'refresh_token': 'secret_refresh_token'},
          'items': [
            {'session_id': 'secret_session_id'},
          ],
        },
      );

      expect(output(), contains('test_user'));
      expect(output(), contains('***'));

      expect(output(), isNot(contains('secret_password')));
      expect(output(), isNot(contains('secret_token')));
      expect(output(), isNot(contains('test@example.com')));
      expect(output(), isNot(contains('secret_refresh_token')));
      expect(output(), isNot(contains('secret_session_id')));
    });

    test('should hide sensitive request headers', () async {
      final dio = createDio();

      await dio.get(
        '/test',
        options: Options(
          headers: {
            'Authorization': 'Bearer secret_auth',
            'Cookie': 'secret_cookie',
            'X-Api-Key': 'secret_api_key',
            'Accept': 'application/json',
          },
        ),
      );

      expect(output(), contains('application/json'));
      expect(output(), isNot(contains('secret_auth')));
      expect(output(), isNot(contains('secret_cookie')));
      expect(output(), isNot(contains('secret_api_key')));
    });

    test('should hide sensitive query parameters', () async {
      final dio = createDio();

      await dio.get(
        '/test',
        queryParameters: {
          'token': 'secret_query_token',
          'email': 'secret@example.com',
          'page': 2,
        },
      );

      expect(output(), contains('page=2'));
      expect(output(), isNot(contains('secret_query_token')));
      expect(output(), isNot(contains('secret@example.com')));
    });

    test('should handle query parameter keys case-insensitively', () async {
      final dio = createDio();

      await dio.get(
        '/test',
        queryParameters: {
          'Access_Token': 'secret_access_token',
          'PASSWORD': 'secret_password',
        },
      );

      expect(output(), isNot(contains('secret_access_token')));
      expect(output(), isNot(contains('secret_password')));
    });

    test('should hide sensitive fields in error response', () async {
      final dio = createDio(
        statusCode: 400,
        responseBody: '''
          {
            "message": "Invalid request",
            "password": "secret_error_password",
            "token": "secret_error_token"
          }
        ''',
      );

      await expectLater(dio.get('/test'), throwsA(isA<DioException>()));

      expect(output(), contains('Invalid request'));
      expect(output(), isNot(contains('secret_error_password')));
      expect(output(), isNot(contains('secret_error_token')));
    });

    test('should omit non-map request body from logs', () async {
      final dio = createDio();

      await dio.post('/test', data: 'secret_raw_body');

      expect(output(), contains('[Request body omitted]'));
      expect(output(), isNot(contains('secret_raw_body')));
    });

    test('should log response status code', () async {
      final dio = createDio(statusCode: 200);

      await dio.get('/test');

      expect(output(), contains('← 200'));
    });

    test('should hide sensitive fields in list error response', () async {
      final dio = createDio(
        statusCode: 400,
        responseBody: '''
          [
            {
              "password": "secret_list_password",
              "message": "Invalid credentials"
            }
          ]
        ''',
      );

      await expectLater(dio.get('/test'), throwsA(isA<DioException>()));

      expect(output(), contains('Invalid credentials'));
      expect(output(), isNot(contains('secret_list_password')));
      expect(output(), contains('***'));
    });

    test('should omit non-map error response from logs', () async {
      final dio = createDio(
        statusCode: 400,
        responseBody: '"secret_raw_error"',
      );

      await expectLater(dio.get('/test'), throwsA(isA<DioException>()));

      expect(output(), contains('[Error response omitted]'));
      expect(output(), isNot(contains('secret_raw_error')));
    });
  });
}
