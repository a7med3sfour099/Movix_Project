enum AppErrorType {
  network,
  cancelled,
  timeout,
  unauthorized,
  forbidden,
  notFound,
  rateLimit,
  server,
  parsing,
  unknown,
}

sealed class AppException implements Exception {
  const AppException({required this.type, this.debugMessage, this.cause});

  final AppErrorType type;
  final String? debugMessage;
  final Object? cause;

  @override
  String toString() => debugMessage ?? type.name;
}

class NetworkException extends AppException {
  const NetworkException({
    super.type = AppErrorType.network,
    super.debugMessage,
    super.cause,
  });
}

class RequestCancelledException extends AppException {
  const RequestCancelledException({
    super.type = AppErrorType.cancelled,
    super.debugMessage,
    super.cause,
  });
}

class RequestTimeoutException extends AppException {
  const RequestTimeoutException({
    super.type = AppErrorType.timeout,
    super.debugMessage,
    super.cause,
  });
}

class UnauthorizedException extends AppException {
  const UnauthorizedException({
    super.type = AppErrorType.unauthorized,
    super.debugMessage,
    super.cause,
  });
}

class ForbiddenException extends AppException {
  const ForbiddenException({
    super.type = AppErrorType.forbidden,
    super.debugMessage,
    super.cause,
  });
}

class NotFoundException extends AppException {
  const NotFoundException({
    super.type = AppErrorType.notFound,
    super.debugMessage,
    super.cause,
  });
}

class RateLimitException extends AppException {
  const RateLimitException({
    super.type = AppErrorType.rateLimit,
    super.debugMessage,
    super.cause,
  });
}

class ServerException extends AppException {
  const ServerException({
    super.type = AppErrorType.server,
    super.debugMessage,
    super.cause,
  });
}

class ParsingException extends AppException {
  const ParsingException({
    super.type = AppErrorType.parsing,
    super.debugMessage,
    super.cause,
  });
}

class UnknownException extends AppException {
  const UnknownException({
    super.type = AppErrorType.unknown,
    super.debugMessage,
    super.cause,
  });
}
