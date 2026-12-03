import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

class LoggingInterceptor extends Interceptor {
  static const _sensitiveHeaders = {
    'authorization',
    'cookie',
    'set-cookie',
    'x-api-key',
  };

  static const _sensitiveFields = {
    'password',
    'token',
    'access_token',
    'refresh_token',
    'session_id',
    'api_key',
    'email',
  };

  dynamic _sanitize(dynamic data) {
    if (data is Map) {
      return data.map((key, value) {
        final normalizedKey = key.toString().toLowerCase();

        if (_sensitiveFields.contains(normalizedKey)) {
          return MapEntry(key, '***');
        }

        return MapEntry(key, _sanitize(value));
      });
    }

    if (data is List) {
      return data.map(_sanitize).toList();
    }

    return data;
  }

  dynamic _sanitizeRequestBody(dynamic data) {
  if (data is Map || data is List) {
    return _sanitize(data);
  }
  return '[Request body omitted]';
}

  Map<String, dynamic> _sanitizeHeaders(Map<String, dynamic> headers) {
    return headers.map((key, value) {
      if (_sensitiveHeaders.contains(key.toLowerCase())) {
        return MapEntry(key, '***');
      }

      return MapEntry(key, value);
    });
  }

  /// Print request options and data object
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (kDebugMode) {
      debugPrint('→ ${options.method} ${options.uri}');
      debugPrint('  headers: ${_sanitizeHeaders(options.headers)}');
      if (options.data != null) {
        debugPrint('  body: ${_sanitizeRequestBody(options.data)}');
      }
    }
    handler.next(options);
  }

  /// Print response status code
  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    if (kDebugMode) {
      debugPrint('← ${response.statusCode} ${response.requestOptions.uri}');
    }
    handler.next(response);
  }

  /// Print error status code
  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (kDebugMode) {
      debugPrint(
        '✖ ${err.response?.statusCode ?? err.type} ${err.requestOptions.uri}',
      );
      if (err.response?.data != null) {
        debugPrint('  error: ${_sanitize(err.response!.data)}');
      }
    }
    handler.next(err);
  }
}
