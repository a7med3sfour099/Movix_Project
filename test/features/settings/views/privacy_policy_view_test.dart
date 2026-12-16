import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:movixapp/features/settings/views/privacy_policy_view.dart';
import 'package:movixapp/l10n/app_localizations.dart';

void main() {
  Widget createWidget() {
    return MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('en'),
      home: const PrivacyPolicyView(),
    );
  }

  group('PrivacyPolicyView', () {
    testWidgets('renders the page and app bar title', (tester) async {
      await tester.pumpWidget(createWidget());

      final l10n = AppLocalizations.of(
        tester.element(find.byType(PrivacyPolicyView)),
      )!;

      expect(find.byType(Scaffold), findsOneWidget);
      expect(find.text(l10n.privacyPolicy), findsOneWidget);
    });

    testWidgets('displays information collection section', (tester) async {
      await tester.pumpWidget(createWidget());

      final l10n = AppLocalizations.of(
        tester.element(find.byType(PrivacyPolicyView)),
      )!;

      expect(
        find.text(l10n.informationWeCollect.toUpperCase()),
        findsOneWidget,
      );
      expect(find.text(l10n.informationWeCollectContent), findsOneWidget);
    });

    testWidgets('displays TMDB integration section', (tester) async {
      await tester.pumpWidget(createWidget());

      final l10n = AppLocalizations.of(
        tester.element(find.byType(PrivacyPolicyView)),
      )!;

      expect(find.text(l10n.tmdbApiIntegration.toUpperCase()), findsOneWidget);
      expect(find.text(l10n.tmdbApiIntegrationContent), findsOneWidget);
    });

    testWidgets('displays local offline storage section', (tester) async {
      await tester.pumpWidget(createWidget());

      final l10n = AppLocalizations.of(
        tester.element(find.byType(PrivacyPolicyView)),
      )!;

      expect(find.text(l10n.localOfflineStorage.toUpperCase()), findsOneWidget);
      expect(find.text(l10n.localOfflineStorageContent), findsOneWidget);
    });
  });
}
