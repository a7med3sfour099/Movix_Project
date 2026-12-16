import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:movixapp/features/settings/views/terms_and_conditions_view.dart';
import 'package:movixapp/l10n/app_localizations.dart';

void main() {
  Widget createWidget() {
    return MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('en'),
      home: const TermsAndConditionsView(),
    );
  }

  group('TermsAndConditionsView', () {
    testWidgets('renders the page and app bar title', (tester) async {
      await tester.pumpWidget(createWidget());

      final l10n = AppLocalizations.of(
        tester.element(find.byType(TermsAndConditionsView)),
      )!;

      expect(find.byType(Scaffold), findsOneWidget);
      expect(find.text(l10n.termsAndConditions), findsOneWidget);
    });

    testWidgets('displays acceptance of terms section', (tester) async {
      await tester.pumpWidget(createWidget());

      final l10n = AppLocalizations.of(
        tester.element(find.byType(TermsAndConditionsView)),
      )!;

      expect(find.text('01'), findsOneWidget);
      expect(find.text(l10n.acceptanceOfTerms.toUpperCase()), findsOneWidget);
      expect(find.text(l10n.acceptanceOfTermsContent), findsOneWidget);
    });

    testWidgets('displays TMDB data and content section', (tester) async {
      await tester.pumpWidget(createWidget());

      final l10n = AppLocalizations.of(
        tester.element(find.byType(TermsAndConditionsView)),
      )!;

      expect(find.text('02'), findsOneWidget);
      expect(find.text(l10n.tmdbDataAndContent.toUpperCase()), findsOneWidget);
      expect(find.text(l10n.tmdbDataAndContentText), findsOneWidget);
    });

    testWidgets('displays limitation of liability section', (tester) async {
      await tester.pumpWidget(createWidget());

      final l10n = AppLocalizations.of(
        tester.element(find.byType(TermsAndConditionsView)),
      )!;

      expect(find.text('03'), findsOneWidget);
      expect(
        find.text(l10n.limitationOfLiability.toUpperCase()),
        findsOneWidget,
      );
      expect(find.text(l10n.limitationOfLiabilityContent), findsOneWidget);
    });
  });
}
