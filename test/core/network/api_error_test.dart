import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:movixapp/core/network/api_error.dart';
import 'package:movixapp/core/network/app_exceptions.dart';

void main() {
  group('ApiError', () {
    DioException createDioException({
      DioExceptionType type = DioExceptionType.unknown,
      int? statusCode,
      dynamic responseData,
      String? message,
      Object? cause,
    }) {
      return DioException(
        requestOptions: RequestOptions(path: '/test'),
        type: type,
        response: statusCode == null
            ? null
            : Response(
                requestOptions: RequestOptions(path: '/test'),
                statusCode: statusCode,
                data: responseData,
              ),
        message: message,
        error: cause,
      );
    }

    group('HTTP status codes', () {
      test('Should map 401 to UnauthorizedException', () {
        final result = ApiError.map(createDioException(statusCode: 401));

        expect(result, isA<UnauthorizedException>());
        expect(result.type, AppErrorType.unauthorized);
      });

      test('Should map 403 to ForbiddenException', () {
        final result = ApiError.map(createDioException(statusCode: 403));

        expect(result, isA<ForbiddenException>());
        expect(result.type, AppErrorType.forbidden);
      });

      test('Should map 404 to NotFoundException', () {
        final result = ApiError.map(createDioException(statusCode: 404));

        expect(result, isA<NotFoundException>());
        expect(result.type, AppErrorType.notFound);
      });

      test('Should map 429 to RateLimitException', () {
        final result = ApiError.map(createDioException(statusCode: 429));

        expect(result, isA<RateLimitException>());
        expect(result.type, AppErrorType.rateLimit);
      });

      test('Should map 500 to ServerException', () {
        final result = ApiError.map(createDioException(statusCode: 500));

        expect(result, isA<ServerException>());
        expect(result.type, AppErrorType.server);
        expect(result.debugMessage, 'HTTP Status: 500');
      });

      test('Should map 599 to ServerException', () {
        final result = ApiError.map(createDioException(statusCode: 599));

        expect(result, isA<ServerException>());
        expect(result.type, AppErrorType.server);
        expect(result.debugMessage, 'HTTP Status: 599');
      });

      test('Should extract server message from status_message', () {
        final result = ApiError.map(
          createDioException(
            statusCode: 401,
            responseData: {'status_message': 'Invalid session'},
          ),
        );

        expect(result.debugMessage, 'Invalid session');
      });

      test('Should extract server message from message field', () {
        final result = ApiError.map(
          createDioException(
            statusCode: 404,
            responseData: {'message': 'Movie not found'},
          ),
        );

        expect(result.debugMessage, 'Movie not found');
      });

      test('Should prioritize status_message over message', () {
        final result = ApiError.map(
          createDioException(
            statusCode: 404,
            responseData: {
              'status_message': 'Primary message',
              'message': 'Secondary message',
            },
          ),
        );

        expect(result.debugMessage, 'Primary message');
      });

      test('Should use server message as debug message for 500', () {
        final result = ApiError.map(
          createDioException(
            statusCode: 500,
            responseData: {'message': 'Internal server error'},
          ),
        );

        expect(result, isA<ServerException>());
        expect(result.type, AppErrorType.server);
        expect(result.debugMessage, 'Internal server error');
      });

      test('Should handle unsupported HTTP status with badResponse', () {
        final result = ApiError.map(
          createDioException(
            type: DioExceptionType.badResponse,
            statusCode: 502,
          ),
        );

        expect(result, isA<ServerException>());
        expect(result.type, AppErrorType.server);
        expect(result.debugMessage, 'HTTP Status: 502');
      });
    });

    group('Dio exception types', () {
      test('Should map connection timeout to RequestTimeoutException', () {
        final result = ApiError.map(
          createDioException(type: DioExceptionType.connectionTimeout),
        );

        expect(result, isA<RequestTimeoutException>());
        expect(result.type, AppErrorType.timeout);
      });

      test('Should map send timeout to RequestTimeoutException', () {
        final result = ApiError.map(
          createDioException(type: DioExceptionType.sendTimeout),
        );

        expect(result, isA<RequestTimeoutException>());
        expect(result.type, AppErrorType.timeout);
      });

      test('Should map receive timeout to RequestTimeoutException', () {
        final result = ApiError.map(
          createDioException(type: DioExceptionType.receiveTimeout),
        );

        expect(result, isA<RequestTimeoutException>());
        expect(result.type, AppErrorType.timeout);
      });

      test('Should map connection error to NetworkException', () {
        final result = ApiError.map(
          createDioException(type: DioExceptionType.connectionError),
        );

        expect(result, isA<NetworkException>());
        expect(result.type, AppErrorType.network);
      });

      test('Should map cancel to RequestCancelledException', () {
        final result = ApiError.map(
          createDioException(type: DioExceptionType.cancel),
        );

        expect(result, isA<RequestCancelledException>());
        expect(result.type, AppErrorType.cancelled);
      });

      test('Should map bad response to ServerException', () {
        final result = ApiError.map(
          createDioException(
            type: DioExceptionType.badResponse,
            statusCode: 502,
          ),
        );

        expect(result, isA<ServerException>());
        expect(result.type, AppErrorType.server);
        expect(result.debugMessage, 'HTTP Status: 502');
      });

      test('Should map unknown errors to UnknownException', () {
        final result = ApiError.map(
          createDioException(
            type: DioExceptionType.unknown,
            message: 'Unexpected error',
          ),
        );

        expect(result, isA<UnknownException>());
        expect(result.type, AppErrorType.unknown);
        expect(result.debugMessage, 'Unexpected error');
      });
    });

    group('Error details', () {
      test('Should preserve original error cause', () {
        final cause = Exception('Original error');

        final result = ApiError.map(
          createDioException(
            type: DioExceptionType.connectionError,
            cause: cause,
          ),
        );

        expect(result.cause, same(cause));
      });

      test('Should ignore empty server messages', () {
        final result = ApiError.map(
          createDioException(statusCode: 404, responseData: {'message': ''}),
        );

        expect(result.debugMessage, 'HTTP Status: 404');
      });

      test('Should ignore non-string server messages', () {
        final result = ApiError.map(
          createDioException(statusCode: 404, responseData: {'message': 123}),
        );

        expect(result.debugMessage, 'HTTP Status: 404');
      });
    });
  });
}
