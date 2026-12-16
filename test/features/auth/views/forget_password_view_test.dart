import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:movixapp/core/services/auth_service.dart';
import 'package:movixapp/features/auth/cubit/forget_password_cubit.dart';
import 'package:movixapp/features/auth/views/forget_password_view.dart';
import 'package:movixapp/l10n/app_localizations.dart';

import '../../../helpers/test_app.dart';

class MockAuthService extends Mock implements AuthService {}

void main() {
  late ForgetPasswordCubit cubit;
  late MockAuthService mockAuthService;

  setUp(() {
    mockAuthService = MockAuthService();
    cubit = ForgetPasswordCubit(service: mockAuthService);
  });

  tearDown(() async {
    await cubit.close();
  });

  Widget buildView({Locale locale = const Locale('en')}) {
    return buildTestApp(
      locale: locale,
      child: BlocProvider.value(value: cubit, child: const ForgetPassword()),
    );
  }

  group('ForgetPassword View', () {
    testWidgets('should display all main elements in English', (tester) async {
      await tester.pumpWidget(buildView());

      final context = tester.element(find.byType(ForgetPassword));
      final l10n = AppLocalizations.of(context)!;

      expect(find.byType(TextFormField), findsOneWidget);
      expect(find.byType(Form), findsOneWidget);
      expect(find.text(l10n.forgetPasswordTitle), findsOneWidget);
      expect(find.text(l10n.email), findsOneWidget);
      expect(find.text(l10n.forgetPasswordDescription), findsOneWidget);
      expect(find.text(l10n.resetPassword), findsOneWidget);
    });

    testWidgets('should display localized content in Arabic', (tester) async {
      await tester.pumpWidget(buildView(locale: const Locale('ar')));

      final context = tester.element(find.byType(ForgetPassword));
      final l10n = AppLocalizations.of(context)!;

      expect(find.text(l10n.forgetPasswordTitle), findsOneWidget);
      expect(find.text(l10n.email), findsOneWidget);
      expect(find.text(l10n.forgetPasswordDescription), findsOneWidget);
      expect(find.text(l10n.resetPassword), findsOneWidget);
    });

    testWidgets('should show validation error for empty email', (tester) async {
      await tester.pumpWidget(buildView());

      final context = tester.element(find.byType(ForgetPassword));
      final l10n = AppLocalizations.of(context)!;

      await tester.tap(find.text(l10n.resetPassword));
      await tester.pumpAndSettle();

      expect(find.text(l10n.validationEmailRequired), findsOneWidget);

      verifyNever(
        () =>
            mockAuthService.sendPasswordResetEmail(email: any(named: 'email')),
      );
    });

    testWidgets('should show validation error for invalid email', (
      tester,
    ) async {
      await tester.pumpWidget(buildView());

      final context = tester.element(find.byType(ForgetPassword));
      final l10n = AppLocalizations.of(context)!;

      await tester.enterText(find.byType(TextFormField), 'invalid-email');

      await tester.tap(find.text(l10n.resetPassword));
      await tester.pumpAndSettle();

      expect(find.text(l10n.validationInvalidEmail), findsOneWidget);

      verifyNever(
        () =>
            mockAuthService.sendPasswordResetEmail(email: any(named: 'email')),
      );
    });

    testWidgets(
      'should send reset email and clear the email field on success',
      (tester) async {
        when(
          () => mockAuthService.sendPasswordResetEmail(
            email: any(named: 'email'),
          ),
        ).thenAnswer((_) async {});

        await tester.pumpWidget(buildView());

        final context = tester.element(find.byType(ForgetPassword));
        final l10n = AppLocalizations.of(context)!;

        await tester.enterText(find.byType(TextFormField), 'user@example.com');

        await tester.tap(find.text(l10n.resetPassword));
        await tester.pumpAndSettle();

        verify(
          () =>
              mockAuthService.sendPasswordResetEmail(email: 'user@example.com'),
        ).called(1);

        expect(cubit.emailController.text, isEmpty);
      },
    );
  });
}
