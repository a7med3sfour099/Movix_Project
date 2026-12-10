import 'package:movixapp/core/network/app_exceptions.dart';
import 'package:movixapp/l10n/app_localizations.dart';

class AppExceptionLocalizer {
  AppExceptionLocalizer._();

  static String getMessage(AppLocalizations l10n, AppException exception) {
    return switch (exception.type) {
      AppErrorType.network => l10n.networkError,
      AppErrorType.cancelled => l10n.requestCancelled,
      AppErrorType.timeout => l10n.requestTimeout,
      AppErrorType.unauthorized => l10n.sessionExpired,
      AppErrorType.forbidden => l10n.permissionDenied,
      AppErrorType.notFound => l10n.requestedItemNotFound,
      AppErrorType.rateLimit => l10n.tooManyRequests,
      AppErrorType.server => l10n.serverError,
      AppErrorType.parsing => l10n.unexpectedResponseFormat,
      AppErrorType.unknown => l10n.unexpectedError,
    };
  }
}
