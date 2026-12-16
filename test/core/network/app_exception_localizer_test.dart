import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:movixapp/core/network/app_exception_localizer.dart';
import 'package:movixapp/core/network/app_exceptions.dart';
import 'package:movixapp/l10n/app_localizations.dart';

void main() {
  late AppLocalizations english;
  late AppLocalizations arabic;

  setUpAll(() async {
    english = await AppLocalizations.delegate.load(const Locale('en'));

    arabic = await AppLocalizations.delegate.load(const Locale('ar'));
  });

  final errorCases = <(AppException, String Function(AppLocalizations))>[
    (const NetworkException(), (l10n) => l10n.networkError),
    (const RequestCancelledException(), (l10n) => l10n.requestCancelled),
    (const RequestTimeoutException(), (l10n) => l10n.requestTimeout),
    (const UnauthorizedException(), (l10n) => l10n.sessionExpired),
    (const ForbiddenException(), (l10n) => l10n.permissionDenied),
    (const NotFoundException(), (l10n) => l10n.requestedItemNotFound),
    (const RateLimitException(), (l10n) => l10n.tooManyRequests),
    (const ServerException(), (l10n) => l10n.serverError),
    (const ParsingException(), (l10n) => l10n.unexpectedResponseFormat),
    (const UnknownException(), (l10n) => l10n.unexpectedError),
  ];

  group('AppExceptionLocalizer', () {
    test('should return the correct English message for every error type', () {
      for (final (exception, expectedMessage) in errorCases) {
        expect(
          AppExceptionLocalizer.getMessage(english, exception),
          expectedMessage(english),
          reason: 'Incorrect English message for ${exception.type}',
        );
      }
    });

    test('should return the correct Arabic message for every error type', () {
      for (final (exception, expectedMessage) in errorCases) {
        expect(
          AppExceptionLocalizer.getMessage(arabic, exception),
          expectedMessage(arabic),
          reason: 'Incorrect Arabic message for ${exception.type}',
        );
      }
    });

    test('should return different messages for different locales', () {
      const exception = NetworkException();

      final englishMessage = AppExceptionLocalizer.getMessage(
        english,
        exception,
      );

      final arabicMessage = AppExceptionLocalizer.getMessage(arabic, exception);

      expect(englishMessage, isNotEmpty);
      expect(arabicMessage, isNotEmpty);
      expect(englishMessage, isNot(equals(arabicMessage)));
    });
  });
}
