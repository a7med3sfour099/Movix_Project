import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:movixapp/features/auth/views/email_verification_success_view.dart';
import 'package:movixapp/l10n/app_localizations.dart';

import '../../../helpers/test_app.dart';

void main() {
  group('EmailVerificationSuccessView', () {
    testWidgets('should display success content in English', (tester) async {
      await tester.pumpWidget(
        buildTestApp(child: const EmailVerificationSuccessView()),
      );

      final context = tester.element(find.byType(EmailVerificationSuccessView));
      final l10n = AppLocalizations.of(context)!;

      expect(find.text(l10n.emailVerifiedTitle), findsOneWidget);
      expect(find.text(l10n.emailVerifiedDescription), findsOneWidget);
      expect(find.text(l10n.continueToLogin), findsOneWidget);
      expect(find.byIcon(Icons.mark_email_read_rounded), findsOneWidget);
    });

    testWidgets('should display success content in Arabic', (tester) async {
      await tester.pumpWidget(
        buildTestApp(
          locale: const Locale('ar'),
          child: const EmailVerificationSuccessView(),
        ),
      );

      final context = tester.element(find.byType(EmailVerificationSuccessView));
      final l10n = AppLocalizations.of(context)!;

      expect(find.text(l10n.emailVerifiedTitle), findsOneWidget);
      expect(find.text(l10n.emailVerifiedDescription), findsOneWidget);
      expect(find.text(l10n.continueToLogin), findsOneWidget);
    });

    testWidgets('should contain an elevated continue button', (tester) async {
      await tester.pumpWidget(
        buildTestApp(child: const EmailVerificationSuccessView()),
      );

      expect(find.byType(ElevatedButton), findsOneWidget);
      expect(find.byIcon(Icons.mark_email_read_rounded), findsOneWidget);
    });
  });
}
