import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:movixapp/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:movixapp/features/onboarding/data/onboarding_prefs.dart';
import 'package:movixapp/features/onboarding/screens/onboarding_screen.dart';

void main() {
  group('OnboardingScreen', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    Widget createWidget() {
      return MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routes: {
          '/': (_) => const OnboardingScreen(),
          '/login': (_) =>
              const Scaffold(body: Text('Login Screen Destination')),
        },
      );
    }

    testWidgets('renders initial page header, title, and Next button', (
      tester,
    ) async {
      await tester.pumpWidget(createWidget());

      expect(find.text('MOVIX'), findsOneWidget);
      expect(find.text('Skip'), findsOneWidget);
      expect(find.text('Discover what you love'), findsOneWidget);
      expect(find.text('Next'), findsOneWidget);
    });

    testWidgets('navigates through pages when Next button is pressed', (
      tester,
    ) async {
      await tester.pumpWidget(createWidget());

      expect(find.text('Discover what you love'), findsOneWidget);

      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();

      expect(find.text('Find your next movie'), findsOneWidget);

      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();

      expect(find.text('Explore every story'), findsOneWidget);

      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();

      expect(find.text('Keep your movie world with you'), findsOneWidget);
      expect(find.text('Get Started'), findsOneWidget);
    });

    testWidgets('tapping Skip marks onboarding seen and navigates to login', (
      tester,
    ) async {
      await tester.pumpWidget(createWidget());

      expect(await OnboardingPrefs.isSeen(), isFalse);

      await tester.tap(find.text('Skip'));
      await tester.pumpAndSettle();

      expect(find.text('Login Screen Destination'), findsOneWidget);
      expect(await OnboardingPrefs.isSeen(), isTrue);
    });

    testWidgets(
      'tapping Get Started on last page marks onboarding seen and navigates to login',
      (tester) async {
        await tester.pumpWidget(createWidget());

        // Advance to page 3
        await tester.tap(find.text('Next'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Next'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Next'));
        await tester.pumpAndSettle();

        expect(find.text('Get Started'), findsOneWidget);

        await tester.tap(find.text('Get Started'));
        await tester.pumpAndSettle();

        expect(find.text('Login Screen Destination'), findsOneWidget);
        expect(await OnboardingPrefs.isSeen(), isTrue);
      },
    );
  });
}
