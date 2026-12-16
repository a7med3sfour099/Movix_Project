import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:movixapp/core/services/auth_service.dart';
import 'package:movixapp/features/auth/cubit/auth_cubit.dart';
import 'package:movixapp/features/auth/views/login_view.dart';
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
    return MaterialApp(
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: BlocProvider.value(value: authCubit, child: const LoginView()),
    );
  }

  group('LoginView', () {
    testWidgets('should display email and password fields', (tester) async {
      await tester.pumpWidget(buildView());

      expect(find.byType(TextFormField), findsNWidgets(2));
      expect(find.byIcon(Icons.email_outlined), findsOneWidget);
      expect(find.byIcon(Icons.lock_outlined), findsOneWidget);
    });

    testWidgets('should display login and social login buttons', (
      tester,
    ) async {
      await tester.pumpWidget(buildView());

      final context = tester.element(find.byType(LoginView));
      final l10n = AppLocalizations.of(context)!;

      expect(find.text(l10n.login), findsNWidgets(2));
      expect(find.text(l10n.continueWithGoogle), findsOneWidget);
      expect(find.text(l10n.continueWithFacebook), findsOneWidget);
      expect(find.text(l10n.continueWithX), findsOneWidget);
    });

    testWidgets('should display guest login option', (tester) async {
      await tester.pumpWidget(buildView());

      final context = tester.element(find.byType(LoginView));
      final l10n = AppLocalizations.of(context)!;

      expect(find.text(l10n.continueAsGuest), findsOneWidget);
      expect(find.text(l10n.guestExploreMessage), findsOneWidget);
    });

    testWidgets('should display forgot password and signup options', (
      tester,
    ) async {
      await tester.pumpWidget(buildView());

      final context = tester.element(find.byType(LoginView));
      final l10n = AppLocalizations.of(context)!;

      expect(find.text(l10n.forgotPassword), findsOneWidget);
      expect(find.text(l10n.dontHaveAccount), findsOneWidget);
      expect(find.text(l10n.signUp), findsOneWidget);
    });

    testWidgets('should display Arabic localization', (tester) async {
      await tester.pumpWidget(buildView(locale: const Locale('ar')));

      final context = tester.element(find.byType(LoginView));
      final l10n = AppLocalizations.of(context)!;

      expect(find.text(l10n.login), findsNWidgets(2));
      expect(find.text(l10n.email), findsOneWidget);
      expect(find.text(l10n.password), findsOneWidget);
      expect(find.text(l10n.continueAsGuest), findsOneWidget);
    });
  });
}
