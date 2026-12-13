import 'package:dio/dio.dart';
import 'package:movixapp/core/network/app_exceptions.dart';

class ApiError {
  ApiError._();

  static AppException map(DioException error) {
    final statusCode = error.response?.statusCode;
    final serverMessage = _extractServerMessage(error.response?.data);

    final fromStatus = _fromStatus(statusCode, serverMessage);
    if (fromStatus != null) return fromStatus;

    return switch (error.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout => RequestTimeoutException(
        debugMessage: error.message,
        cause: error.error,
      ),
      DioExceptionType.connectionError => NetworkException(
        debugMessage: error.message,
        cause: error.error,
      ),
      DioExceptionType.cancel => RequestCancelledException(
        debugMessage: error.message,
        cause: error.error,
      ),
      DioExceptionType.badResponse => ServerException(
        debugMessage: serverMessage ?? 'Status $statusCode: ${error.message}',
        cause: error.error,
      ),
      _ => UnknownException(debugMessage: error.message, cause: error.error),
    };
  }

  static AppException? _fromStatus(int? status, String? serverMessage) {
    if (status == null) return null;
    final debugMessage = serverMessage ?? 'HTTP Status: $status';

    return switch (status) {
      401 => UnauthorizedException(debugMessage: debugMessage),
      403 => ForbiddenException(debugMessage: debugMessage),
      404 => NotFoundException(debugMessage: debugMessage),
      429 => RateLimitException(debugMessage: debugMessage),
      >= 500 && <= 599 => ServerException(debugMessage: debugMessage),
      _ => null,
    };
  }

  static String? _extractServerMessage(dynamic data) {
    if (data is Map) {
      final message = data['status_message'] ?? data['message'];

      if (message is String && message.isNotEmpty) {
        return message;
      }
    }

    return null;
  }
}
