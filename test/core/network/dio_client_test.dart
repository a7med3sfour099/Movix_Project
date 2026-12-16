import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:movixapp/core/network/dio_client.dart';
import 'package:movixapp/core/network/loggin_interceptor.dart';
import 'package:movixapp/core/network/retry_interceptor.dart';
import 'package:movixapp/core/network/tmdb_config.dart';

void main() {
  group('DioClient', () {
    late Dio dio;

    setUpAll(() {
      dio = DioClient.instance.dio;
    });

    test('should return the same singleton instance', () {
      expect(DioClient(), same(DioClient.instance));
      expect(DioClient().dio, same(dio));
    });

    test('should use the correct TMDB base URL', () {
      expect(dio.options.baseUrl, TmdbConfig.baseUrl);
    });

    test('should configure the correct timeouts', () {
      expect(dio.options.connectTimeout, const Duration(seconds: 15));
      expect(dio.options.receiveTimeout, const Duration(seconds: 15));
      expect(dio.options.sendTimeout, const Duration(seconds: 15));
    });

    test('should use JSON response type', () {
      expect(dio.options.responseType, ResponseType.json);
    });

    test('should configure default request headers', () {
      expect(dio.options.headers['Accept'], 'application/json');

      expect(dio.options.headers['Content-Type'], 'application/json');
    });

    test('should register all required interceptors in order', () {
      expect(dio.interceptors, hasLength(4));

      // Dio adds its default interceptor at index 0.
      expect(dio.interceptors[1], isA<InterceptorsWrapper>());
      expect(dio.interceptors[2], isA<RetryInterceptor>());
      expect(dio.interceptors[3], isA<LoggingInterceptor>());
    });
  });
}
