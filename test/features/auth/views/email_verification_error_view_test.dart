import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:movixapp/features/auth/views/email_verification_error_view.dart';
import 'package:movixapp/l10n/app_localizations.dart';

import '../../../helpers/test_app.dart';

void main() {
  group('EmailVerificationErrorView', () {
    testWidgets('should display the error content in English', (tester) async {
      await tester.pumpWidget(
        buildTestApp(child: const EmailVerificationErrorView()),
      );

      final context = tester.element(find.byType(EmailVerificationErrorView));
      final l10n = AppLocalizations.of(context)!;

      expect(find.text(l10n.emailVerificationErrorTitle), findsOneWidget);
      expect(find.text(l10n.emailVerificationErrorDescription), findsOneWidget);
      expect(find.text(l10n.continueToLogin), findsOneWidget);
      expect(find.byIcon(Icons.link_off_rounded), findsOneWidget);
    });

    testWidgets('should display the error content in Arabic', (tester) async {
      await tester.pumpWidget(
        buildTestApp(
          locale: const Locale('ar'),
          child: const EmailVerificationErrorView(),
        ),
      );

      final context = tester.element(find.byType(EmailVerificationErrorView));
      final l10n = AppLocalizations.of(context)!;

      expect(find.text(l10n.emailVerificationErrorTitle), findsOneWidget);
      expect(find.text(l10n.emailVerificationErrorDescription), findsOneWidget);
      expect(find.text(l10n.continueToLogin), findsOneWidget);
    });

    testWidgets('should contain a continue to login button', (tester) async {
      await tester.pumpWidget(
        buildTestApp(child: const EmailVerificationErrorView()),
      );

      expect(find.byType(ElevatedButton), findsOneWidget);
      expect(find.byIcon(Icons.link_off_rounded), findsOneWidget);
    });
  });
}
