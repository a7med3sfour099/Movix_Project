import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:movixapp/core/services/auth_service.dart';
import 'package:movixapp/features/auth/views/reset_password_view.dart';
import 'package:movixapp/l10n/app_localizations.dart';

import '../../../helpers/test_app.dart';

class MockAuthService extends Mock implements AuthService {}

void main() {
  late MockAuthService mockAuthService;

  setUp(() {
    mockAuthService = MockAuthService();
  });

  Widget buildView({Locale locale = const Locale('en')}) {
    return buildTestApp(
      locale: locale,
      child: ResetPassword(oobCode: 'test-oob-code', service: mockAuthService),
    );
  }

  group('ResetPassword View', () {
    testWidgets('should display all password fields', (tester) async {
      await tester.pumpWidget(buildView());

      expect(find.byType(TextFormField), findsNWidgets(2));
      expect(find.byType(Form), findsOneWidget);
      expect(find.byType(ElevatedButton), findsOneWidget);
    });

    testWidgets('should display password labels in English', (tester) async {
      await tester.pumpWidget(buildView());

      final context = tester.element(find.byType(ResetPassword));
      final l10n = AppLocalizations.of(context)!;

      expect(find.text(l10n.newPassword), findsOneWidget);
      expect(find.text(l10n.confirmPassword), findsNWidgets(2));
      expect(find.text(l10n.resetPassword), findsNWidgets(2));
      expect(find.text(l10n.passwordMustMatch), findsOneWidget);
    });

    testWidgets('should display password labels in Arabic', (tester) async {
      await tester.pumpWidget(buildView(locale: const Locale('ar')));

      final context = tester.element(find.byType(ResetPassword));
      final l10n = AppLocalizations.of(context)!;

      expect(find.text(l10n.newPassword), findsOneWidget);
      expect(find.text(l10n.confirmPassword), findsNWidgets(2));
      expect(find.text(l10n.resetPassword), findsNWidgets(2));
      expect(find.text(l10n.passwordMustMatch), findsOneWidget);
    });

    testWidgets('should display password visibility controls', (tester) async {
      await tester.pumpWidget(buildView());

      final context = tester.element(find.byType(ResetPassword));
      final l10n = AppLocalizations.of(context)!;

      expect(find.byTooltip(l10n.showPassword), findsNWidgets(2));
    });

    testWidgets('should show validation errors for empty passwords', (
      tester,
    ) async {
      await tester.pumpWidget(buildView());

      final context = tester.element(find.byType(ResetPassword));
      final l10n = AppLocalizations.of(context)!;

      await tester.tap(find.byType(ElevatedButton));
      await tester.pumpAndSettle();

      expect(find.text(l10n.validationPasswordRequired), findsOneWidget);
      expect(find.text(l10n.validationConfirmPassword), findsOneWidget);

      verifyNever(
        () => mockAuthService.confirmPasswordReset(
          oobCode: any(named: 'oobCode'),
          newPassword: any(named: 'newPassword'),
        ),
      );
    });

    testWidgets('should show error when passwords do not match', (
      tester,
    ) async {
      await tester.pumpWidget(buildView());

      final context = tester.element(find.byType(ResetPassword));
      final l10n = AppLocalizations.of(context)!;

      await tester.enterText(find.byType(TextFormField).at(0), 'StrongPass1!');

      await tester.enterText(
        find.byType(TextFormField).at(1),
        'DifferentPass1!',
      );

      await tester.tap(find.byType(ElevatedButton));
      await tester.pumpAndSettle();

      expect(find.text(l10n.validationPasswordsMismatch), findsOneWidget);

      verifyNever(
        () => mockAuthService.confirmPasswordReset(
          oobCode: any(named: 'oobCode'),
          newPassword: any(named: 'newPassword'),
        ),
      );
    });
  });
}
