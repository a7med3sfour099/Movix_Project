import 'package:flutter_test/flutter_test.dart';
import 'package:movixapp/core/network/app_exceptions.dart';

void main() {
  group('AppException', () {
    test('should store type, debugMessage, and cause', () {
      final cause = Exception('Original error');

      const exception = NetworkException(debugMessage: 'Debug details');

      expect(exception.type, AppErrorType.network);
      expect(exception.debugMessage, 'Debug details');
      expect(exception.cause, isNull);
      expect(exception.toString(), 'Debug details');

      final exceptionWithCause = NetworkException(cause: cause);

      expect(exceptionWithCause.cause, same(cause));
    });

    test('toString should return type name when debugMessage is null', () {
      const exception = NetworkException();

      expect(exception.toString(), 'network');
    });
  });

  group('Exception types', () {
    test('NetworkException', () {
      expect(const NetworkException().type, AppErrorType.network);
    });

    test('RequestCancelledException', () {
      expect(const RequestCancelledException().type, AppErrorType.cancelled);
    });

    test('RequestTimeoutException', () {
      expect(const RequestTimeoutException().type, AppErrorType.timeout);
    });

    test('UnauthorizedException', () {
      expect(const UnauthorizedException().type, AppErrorType.unauthorized);
    });

    test('ForbiddenException', () {
      expect(const ForbiddenException().type, AppErrorType.forbidden);
    });

    test('NotFoundException', () {
      expect(const NotFoundException().type, AppErrorType.notFound);
    });

    test('RateLimitException', () {
      expect(const RateLimitException().type, AppErrorType.rateLimit);
    });

    test('ServerException', () {
      expect(const ServerException().type, AppErrorType.server);
    });

    test('ParsingException', () {
      expect(const ParsingException().type, AppErrorType.parsing);
    });

    test('UnknownException', () {
      expect(const UnknownException().type, AppErrorType.unknown);
    });
  });

  group('Custom debug messages', () {
    test('should allow overriding debugMessage', () {
      const exception = UnauthorizedException(debugMessage: '401 Unauthorized');

      expect(exception.type, AppErrorType.unauthorized);
      expect(exception.debugMessage, '401 Unauthorized');
      expect(exception.toString(), '401 Unauthorized');
    });
  });
}
