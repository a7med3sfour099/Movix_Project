import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:movixapp/features/actors/widgets/aliases_card.dart';
import 'package:movixapp/l10n/app_localizations.dart';

void main() {
  group('AliasesCard', () {
    testWidgets('renders nothing when aliases are empty', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(body: AliasesCard(aliases: [])),
        ),
      );

      expect(find.text('Known Aliases'), findsNothing);
      expect(find.byType(SizedBox), findsOneWidget);
    });

    testWidgets('displays title and all aliases', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: AliasesCard(
              aliases: ['Tom Hanks', 'Thomas Jeffrey Hanks', 'Tommy'],
            ),
          ),
        ),
      );

      expect(find.text('Known Aliases'), findsOneWidget);
      expect(find.text('Tom Hanks'), findsOneWidget);
      expect(find.text('Thomas Jeffrey Hanks'), findsOneWidget);
      expect(find.text('Tommy'), findsOneWidget);
    });

    testWidgets('displays maximum 8 aliases by default', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: AliasesCard(
              aliases: List.generate(10, (index) => 'Alias $index'),
            ),
          ),
        ),
      );

      for (var i = 0; i < 8; i++) {
        expect(find.text('Alias $i'), findsOneWidget);
      }

      expect(find.text('Alias 8'), findsNothing);
      expect(find.text('Alias 9'), findsNothing);
    });

    testWidgets('respects custom maxItems', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: AliasesCard(
              aliases: ['Alias 1', 'Alias 2', 'Alias 3', 'Alias 4'],
              maxItems: 2,
            ),
          ),
        ),
      );

      expect(find.text('Alias 1'), findsOneWidget);
      expect(find.text('Alias 2'), findsOneWidget);
      expect(find.text('Alias 3'), findsNothing);
      expect(find.text('Alias 4'), findsNothing);
    });

    testWidgets('handles maxItems greater than aliases count', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: AliasesCard(aliases: ['Alias 1', 'Alias 2'], maxItems: 5),
          ),
        ),
      );

      expect(find.text('Alias 1'), findsOneWidget);
      expect(find.text('Alias 2'), findsOneWidget);
    });
  });
}
