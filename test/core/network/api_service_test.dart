import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:movixapp/core/network/api_service.dart';
import 'package:movixapp/core/network/app_exceptions.dart';
import 'package:movixapp/core/network/result.dart';

void main() {
  late Dio dio;
  late ApiService apiService;
  late RequestOptions capturedRequest;

  setUp(() {
    dio = Dio(BaseOptions(baseUrl: 'https://example.com'));

    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          capturedRequest = options;

          handler.resolve(
            Response(
              requestOptions: options,
              data: {'id': 1, 'name': 'Test Movie'},
            ),
          );
        },
      ),
    );

    apiService = ApiService.test(dio: dio);
  });

  group('ApiService CRUD methods', () {
    test('POST sends query parameters', () async {
      await apiService.post<Map<String, dynamic>>(
        '/movies',
        query: {'page': 2},
        parser: (json) => json as Map<String, dynamic>,
      );

      expect(capturedRequest.queryParameters['page'], 2);
    });

    test('PUT sends query parameters', () async {
      await apiService.put<Map<String, dynamic>>(
        '/movies/1',
        query: {'language': 'en-US'},
        parser: (json) => json as Map<String, dynamic>,
      );

      expect(capturedRequest.queryParameters['language'], 'en-US');
    });

    test('DELETE sends body and query parameters', () async {
      await apiService.delete<Map<String, dynamic>>(
        '/movies/1',
        body: {'reason': 'remove'},
        query: {'force': true},
        parser: (json) => json as Map<String, dynamic>,
      );

      expect(capturedRequest.method, 'DELETE');
      expect(capturedRequest.data, {'reason': 'remove'});
      expect(capturedRequest.queryParameters['force'], true);
    });

    test('GET sends the correct request and parses response', () async {
      final result = await apiService.get<Map<String, dynamic>>(
        '/movies',
        query: {'page': 1},
        parser: (json) => json as Map<String, dynamic>,
      );

      expect(result, isA<Success<Map<String, dynamic>>>());

      if (result is Success<Map<String, dynamic>>) {
        expect(result.dataOrNull?['name'], 'Test Movie');
      }

      expect(capturedRequest.method, 'GET');
      expect(capturedRequest.path, '/movies');
      expect(capturedRequest.queryParameters['page'], 1);
    });

    test('POST sends body and parses response', () async {
      final result = await apiService.post<Map<String, dynamic>>(
        '/movies',
        body: {'title': 'Test Movie'},
        parser: (json) => json as Map<String, dynamic>,
      );

      expect(result, isA<Success<Map<String, dynamic>>>());
      expect(capturedRequest.method, 'POST');
      expect(capturedRequest.data, {'title': 'Test Movie'});
    });

    test('PUT sends body and parses response', () async {
      final result = await apiService.put<Map<String, dynamic>>(
        '/movies/1',
        body: {'title': 'Updated Movie'},
        parser: (json) => json as Map<String, dynamic>,
      );

      expect(result, isA<Success<Map<String, dynamic>>>());
      expect(capturedRequest.method, 'PUT');
      expect(capturedRequest.path, '/movies/1');
      expect(capturedRequest.data, {'title': 'Updated Movie'});
    });

    test('DELETE sends the correct request', () async {
      final result = await apiService.delete<Map<String, dynamic>>(
        '/movies/1',
        parser: (json) => json as Map<String, dynamic>,
      );

      expect(result, isA<Success<Map<String, dynamic>>>());
      expect(capturedRequest.method, 'DELETE');
      expect(capturedRequest.path, '/movies/1');
    });
  });

  group('ApiService error handling', () {
    test('preserves AppException thrown by parser', () async {
      final exception = NotFoundException(debugMessage: 'Movie not found');

      final result = await apiService.get<String>(
        '/movies',
        parser: (_) => throw exception,
      );

      expect(result, isA<Failure<String>>());

      if (result is Failure<String>) {
        expect(result.exceptionOrNull, same(exception));
        expect(result.exceptionOrNull, isA<NotFoundException>());
      }
    });
    test('returns ParsingException when parser fails', () async {
      final result = await apiService.get<String>(
        '/movies',
        parser: (_) => throw const FormatException('Invalid response'),
      );

      expect(result, isA<Failure<String>>());

      if (result is Failure<String>) {
        expect(result.exceptionOrNull, isA<ParsingException>());
      }
    });

    test('returns failure when Dio request fails', () async {
      dio.interceptors.clear();

      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            handler.reject(
              DioException(
                requestOptions: options,
                type: DioExceptionType.connectionError,
                message: 'Connection failed',
              ),
            );
          },
        ),
      );

      final result = await apiService.get<String>(
        '/movies',
        parser: (json) => json.toString(),
      );

      expect(result, isA<Failure<String>>());
      if (result is Failure<String>) {
        expect(result.exceptionOrNull, isA<NetworkException>());
        expect(result.exceptionOrNull?.debugMessage, 'Connection failed');
      }
    });
  });
}
