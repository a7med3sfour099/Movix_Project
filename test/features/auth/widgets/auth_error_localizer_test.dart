import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:movixapp/core/network/firebase_error_handler.dart';
import 'package:movixapp/features/auth/widgets/auth_error_localizer.dart';
import 'package:movixapp/l10n/app_localizations.dart';
import '../../../helpers/test_app.dart';

void main() {
  group('AuthErrorLocalizer', () {
    Future<void> verifyAllErrors(
      WidgetTester tester, {
      required Locale locale,
    }) async {
      await tester.pumpWidget(
        buildTestApp(locale: locale, child: const SizedBox()),
      );

      await tester.pumpAndSettle();

      final context = tester.element(find.byType(SizedBox));
      final l10n = AppLocalizations.of(context)!;

      final expectedMessages = <AuthError, String>{
        AuthError.emailAlreadyInUse: l10n.authEmailAlreadyInUse,
        AuthError.invalidEmail: l10n.authInvalidEmail,
        AuthError.noCurrentUser: l10n.authNoCurrentUser,
        AuthError.weakPassword: l10n.authWeakPassword,
        AuthError.operationNotAllowed: l10n.authOperationNotAllowed,
        AuthError.userNotFound: l10n.authUserNotFound,
        AuthError.invalidCredential: l10n.authInvalidCredential,
        AuthError.userDisabled: l10n.authUserDisabled,
        AuthError.networkRequestFailed: l10n.authNetworkError,
        AuthError.tooManyRequests: l10n.authTooManyRequests,
        AuthError.requiresRecentLogin: l10n.authRequiresRecentLogin,
        AuthError.credentialAlreadyInUse: l10n.authCredentialAlreadyInUse,
        AuthError.emailNotVerified: l10n.authEmailNotVerified,
        AuthError.unknown: l10n.authUnknownError,
      };

      expect(expectedMessages, hasLength(AuthError.values.length));

      for (final entry in expectedMessages.entries) {
        expect(
          AuthErrorLocalizer.getMessage(context, entry.key),
          entry.value,
          reason: 'Incorrect localized message for ${entry.key}',
        );
      }
    }

    testWidgets('should return correct English messages for all errors', (
      tester,
    ) async {
      await verifyAllErrors(tester, locale: const Locale('en'));
    });

    testWidgets('should return correct Arabic messages for all errors', (
      tester,
    ) async {
      await verifyAllErrors(tester, locale: const Locale('ar'));
    });
  });
}
