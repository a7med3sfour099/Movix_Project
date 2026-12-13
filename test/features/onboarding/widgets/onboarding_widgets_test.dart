import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:movixapp/features/onboarding/data/onboarding_data.dart';
import 'package:movixapp/features/onboarding/widgets/onboarding_dots.dart';
import 'package:movixapp/features/onboarding/widgets/onboarding_page_layout.dart';
import 'package:movixapp/features/onboarding/widgets/onboarding_parts.dart';
import 'package:movixapp/features/onboarding/widgets/onboarding_scene_1.dart';
import 'package:movixapp/features/onboarding/widgets/onboarding_scene_2.dart';
import 'package:movixapp/features/onboarding/widgets/onboarding_scene_3.dart';
import 'package:movixapp/features/onboarding/widgets/onboarding_scene_4.dart';
import 'package:movixapp/l10n/app_localizations.dart';

void main() {
  group('OnboardingDots', () {
    testWidgets('renders correct number of animated containers', (
      tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(body: OnboardingDots(count: 4, current: 1)),
        ),
      );

      final animatedContainers = find.byType(AnimatedContainer);
      expect(animatedContainers, findsNWidgets(4));
    });
  });

  group('OnboardingPageLayout', () {
    testWidgets('renders tagline, title, description and illustration', (
      tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: OnboardingPageLayout(
              illustration: Text('Custom Illustration'),
              tagline: 'Your taste. Your universe.',
              title: 'Discover what you love',
              description: 'Pick your genres and languages.',
            ),
          ),
        ),
      );

      expect(find.text('Custom Illustration'), findsOneWidget);
      expect(find.text('YOUR TASTE. YOUR UNIVERSE.'), findsOneWidget);
      expect(find.text('Discover what you love'), findsOneWidget);
      expect(find.text('Pick your genres and languages.'), findsOneWidget);
    });
  });

  group('GlassCard & PosterImage', () {
    testWidgets('GlassCard renders child content', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(body: GlassCard(child: Text('Glass Card Content'))),
        ),
      );

      expect(find.text('Glass Card Content'), findsOneWidget);
    });

    testWidgets('PosterImage renders fallback when url is null', (
      tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(body: PosterImage(url: null)),
        ),
      );

      expect(find.byType(PosterImage), findsOneWidget);
    });
  });

  group('Onboarding Scenes', () {
    final data = OnboardingData.preset;

    testWidgets('OnboardingScene1 renders successfully', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: Center(
              child: SizedBox(
                height: 700,
                width: 450,
                child: OnboardingScene1(data: data),
              ),
            ),
          ),
        ),
      );

      expect(find.text('Set your scene.'), findsOneWidget);
    });

    testWidgets('OnboardingScene2 renders successfully', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: Center(
              child: SizedBox(
                height: 700,
                width: 450,
                child: OnboardingScene2(data: data),
              ),
            ),
          ),
        ),
      );

      expect(find.text('Search movies, series, actors'), findsOneWidget);
      expect(find.text('Avengers: Doomsday'), findsOneWidget);
    });

    testWidgets('OnboardingScene3 renders successfully', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: Center(
              child: SizedBox(
                height: 700,
                width: 450,
                child: OnboardingScene3(data: data),
              ),
            ),
          ),
        ),
      );

      expect(find.text('ABOUT THE FILM'), findsOneWidget);
      expect(find.text('Avengers: Doomsday'), findsOneWidget);
    });

    testWidgets('OnboardingScene4 renders successfully', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: Center(
              child: SizedBox(
                height: 700,
                width: 450,
                child: OnboardingScene4(data: data),
              ),
            ),
          ),
        ),
      );

      final context = tester.element(find.byType(OnboardingScene4));
      final l10n = AppLocalizations.of(context)!;

      expect(find.text(l10n.favorites), findsOneWidget);
      expect(find.text(l10n.rateThisMovie), findsOneWidget);
    });
  });
}
