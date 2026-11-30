import 'package:dio/dio.dart';
import 'dart:io' show HttpDate;

class RetryInterceptor extends Interceptor {
  RetryInterceptor(this._dio, {this.maxRetries = 3});

  final Dio _dio;
  final int maxRetries;

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final method = err.requestOptions.method.toUpperCase();

    final isSafeMethod = const {'GET', 'HEAD', 'OPTIONS'}.contains(method);

    final statusCode = err.response?.statusCode;

    final retryable =
        isSafeMethod &&
        (err.type == DioExceptionType.connectionTimeout ||
            err.type == DioExceptionType.receiveTimeout ||
            err.type == DioExceptionType.connectionError ||
            statusCode == 429 ||
            (statusCode != null && statusCode >= 500));

    final attempt = (err.requestOptions.extra['retry_attempt'] as int?) ?? 0;

    if (!retryable || attempt >= maxRetries) {
      return handler.next(err);
    }

    final retryAfter = _getRetryAfter(err);

    await Future.delayed(
      retryAfter ?? Duration(milliseconds: 400 * (1 << attempt)),
    );

    final options = err.requestOptions..extra['retry_attempt'] = attempt + 1;

    try {
      final response = await _dio.fetch(options);
      handler.resolve(response);
    } on DioException catch (e) {
      handler.next(e);
    }
  }

  Duration? _getRetryAfter(DioException err) {
    if (err.response?.statusCode != 429) return null;

    final value = err.response?.headers.value('retry-after')?.trim();

    if (value == null || value.isEmpty) return null;

    // Retry-After in seconds
    final seconds = int.tryParse(value);

    if (seconds != null && seconds >= 0) {
      return Duration(seconds: seconds);
    }

    // Retry-After as HTTP date
    try {
      final retryDate = HttpDate.parse(value);
      final delay = retryDate.difference(DateTime.now().toUtc());

      return delay.isNegative ? Duration.zero : delay;
    } on FormatException {
      return null;
    }
  }
}
