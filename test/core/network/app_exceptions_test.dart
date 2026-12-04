import 'package:flutter_test/flutter_test.dart';
import 'package:movixapp/core/network/app_exceptions.dart';

void main() {
  group('AppException', () {
    test('should store userMessage, debugMessage, and cause', () {
      final cause = Exception('Original error');

      const exception = NetworkException(
        userMessage: 'Custom message',
        debugMessage: 'Debug details',
      );

      expect(exception.userMessage, 'Custom message');
      expect(exception.debugMessage, 'Debug details');
      expect(exception.cause, isNull);
      expect(exception.toString(), 'Debug details');

      final exceptionWithCause = NetworkException(cause: cause);
      expect(exceptionWithCause.cause, same(cause));
    });

    test('toString should return userMessage when debugMessage is null', () {
      const exception = NetworkException(userMessage: 'Network error');

      expect(exception.toString(), 'Network error');
    });
  });

  group('Exception default messages', () {
    test('NetworkException', () {
      expect(
        const NetworkException().userMessage,
        'No internet connection. Please check your network.',
      );
    });

    test('RequestCancelledException', () {
      expect(
        const RequestCancelledException().userMessage,
        'Request was cancelled.',
      );
    });

    test('RequestTimeoutException', () {
      expect(
        const RequestTimeoutException().userMessage,
        'The request took too long. Please try again.',
      );
    });

    test('UnauthorizedException', () {
      expect(
        const UnauthorizedException().userMessage,
        'Session expired. Please sign in again.',
      );
    });

    test('ForbiddenException', () {
      expect(
        const ForbiddenException().userMessage,
        "You don't have permission to do that.",
      );
    });

    test('NotFoundException', () {
      expect(
        const NotFoundException().userMessage,
        'The requested item was not found.',
      );
    });

    test('RateLimitException', () {
      expect(
        const RateLimitException().userMessage,
        'Too many requests. Please try again later.',
      );
    });

    test('ServerException', () {
      expect(
        const ServerException().userMessage,
        'Something went wrong on the server. Please try again.',
      );
    });

    test('ParsingException', () {
      expect(
        const ParsingException().userMessage,
        'Unexpected response format.',
      );
    });

    test('UnknownException', () {
      expect(
        const UnknownException().userMessage,
        'An unexpected error occurred. Please try again.',
      );
    });
  });

  group('Custom messages', () {
    test('should allow overriding default messages', () {
      const exception = UnauthorizedException(
        userMessage: 'Please login again',
        debugMessage: '401 Unauthorized',
      );

      expect(exception.userMessage, 'Please login again');
      expect(exception.debugMessage, '401 Unauthorized');
      expect(exception.toString(), '401 Unauthorized');
    });
  });
}
