import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

import 'package:movixapp/core/services/auth_service.dart';
import 'package:movixapp/features/auth/cubit/auth_cubit.dart';
import 'package:movixapp/features/auth/views/signup_view.dart';
import 'package:movixapp/l10n/app_localizations.dart';

class MockAuthService extends Mock implements AuthService {}

void main() {
  late MockAuthService mockAuthService;
  late AuthCubit authCubit;

  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
  });

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    mockAuthService = MockAuthService();
    authCubit = AuthCubit(service: mockAuthService);
  });

  tearDown(() async {
    await authCubit.close();
  });

  Widget buildView({Locale locale = const Locale('en')}) {
    return ResponsiveSizer(
      builder: (context, orientation, screenType) {
        return MaterialApp(
          locale: locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: BlocProvider.value(value: authCubit, child: const SignupView()),
        );
      },
    );
  }

  group('SignupView', () {
    testWidgets('should display all signup fields', (tester) async {
      await tester.pumpWidget(buildView());

      expect(find.byType(TextFormField), findsNWidgets(4));
      expect(find.byIcon(Icons.person_2_outlined), findsOneWidget);
      expect(find.byIcon(Icons.email_outlined), findsOneWidget);
      expect(find.byIcon(Icons.lock_outlined), findsNWidgets(2));
    });

    testWidgets('should display create account and login options', (
      tester,
    ) async {
      await tester.pumpWidget(buildView());

      final context = tester.element(find.byType(SignupView));
      final l10n = AppLocalizations.of(context)!;

      expect(find.text(l10n.createAccount), findsNWidgets(2));
      expect(find.text(l10n.alreadyHaveAccount), findsOneWidget);
      expect(find.text(l10n.login), findsOneWidget);
    });

    testWidgets('should display password requirements', (tester) async {
      await tester.pumpWidget(buildView());

      final context = tester.element(find.byType(SignupView));
      final l10n = AppLocalizations.of(context)!;

      expect(find.text(l10n.passwordMustMatch), findsOneWidget);
    });

    testWidgets('should display English localization', (tester) async {
      await tester.pumpWidget(buildView());

      final context = tester.element(find.byType(SignupView));
      final l10n = AppLocalizations.of(context)!;

      expect(find.text(l10n.name), findsOneWidget);
      expect(find.text(l10n.email), findsOneWidget);
      expect(find.text(l10n.password), findsOneWidget);
      expect(find.text(l10n.confirmPassword), findsNWidgets(2));
    });

    testWidgets('should display Arabic localization', (tester) async {
      await tester.pumpWidget(buildView(locale: const Locale('ar')));

      final context = tester.element(find.byType(SignupView));
      final l10n = AppLocalizations.of(context)!;

      expect(find.text(l10n.name), findsOneWidget);
      expect(find.text(l10n.email), findsOneWidget);
      expect(find.text(l10n.password), findsOneWidget);
      expect(find.text(l10n.createAccount), findsNWidgets(2));
      expect(find.text(l10n.alreadyHaveAccount), findsOneWidget);
    });
  });
}
