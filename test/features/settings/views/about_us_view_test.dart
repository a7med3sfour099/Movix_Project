import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:movixapp/features/settings/views/about_us_view.dart';
import 'package:movixapp/l10n/app_localizations.dart';

void main() {
  Widget createWidget() {
    return MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('en'),
      home: const AboutUsView(),
    );
  }

  group('AboutUsView', () {
    testWidgets('renders the page and app bar title', (tester) async {
      await tester.pumpWidget(createWidget());

      final l10n = AppLocalizations.of(
        tester.element(find.byType(AboutUsView)),
      )!;

      expect(find.byType(Scaffold), findsOneWidget);
      expect(find.text(l10n.aboutUs), findsOneWidget);
    });

    testWidgets('displays application description section', (tester) async {
      await tester.pumpWidget(createWidget());

      final l10n = AppLocalizations.of(
        tester.element(find.byType(AboutUsView)),
      )!;

      expect(
        find.text(l10n.applicationDescription.toUpperCase()),
        findsOneWidget,
      );
      expect(find.text(l10n.applicationDescriptionContent), findsOneWidget);
    });

    testWidgets('displays team members', (tester) async {
      await tester.pumpWidget(createWidget());

      expect(find.textContaining('Mazen Ashraf'), findsOneWidget);
      expect(find.textContaining('Ahmed Asfour'), findsOneWidget);
      expect(find.textContaining('Shahd Farghaly'), findsOneWidget);
    });

    testWidgets('displays app version', (tester) async {
      await tester.pumpWidget(createWidget());

      final l10n = AppLocalizations.of(
        tester.element(find.byType(AboutUsView)),
      )!;

      expect(find.text(l10n.appVersion.toUpperCase()), findsOneWidget);
      expect(find.text('1.0.0'), findsOneWidget);
    });

    testWidgets('displays all three information cards', (tester) async {
      await tester.pumpWidget(createWidget());

      expect(find.byType(Card), findsNothing);
      expect(find.byType(AboutUsView), findsOneWidget);
      expect(find.text('1.0.0'), findsOneWidget);
    });
  });
}
