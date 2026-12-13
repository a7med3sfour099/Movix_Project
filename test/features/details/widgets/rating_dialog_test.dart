import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:movixapp/features/details/widgets/rating_dialog.dart';
import 'package:movixapp/l10n/app_localizations.dart';

void main() {
  testWidgets('selects a rating and returns it when submitted', (tester) async {
    int? result;
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () async {
                result = await showDialog<int>(
                  context: context,
                  builder: (_) => const RatingDialog(mediaType: 'movie'),
                );
              },
              child: const Text('Open rating'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open rating'));
    await tester.pumpAndSettle();
    expect(find.text('Rate this Movie'), findsOneWidget);

    await tester.tap(find.byType(IconButton).at(4));
    await tester.pump();
    expect(find.text('4 / 5'), findsOneWidget);
    await tester.tap(find.text('Submit Rating'));
    await tester.pumpAndSettle();

    expect(result, 4);
  });

  testWidgets('describes a TV rating and allows cancelling', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: Center(child: RatingDialog(mediaType: 'tv', initialRating: 2)),
        ),
      ),
    );

    final context = tester.element(find.byType(RatingDialog));
    final l10n = AppLocalizations.of(context)!;

    expect(find.text(l10n.rateThisTvShow), findsOneWidget);
    expect(find.text('2 / 5'), findsOneWidget);
    await tester.tap(find.text(l10n.cancel));
    await tester.pumpAndSettle();
    expect(find.byType(RatingDialog), findsNothing);
  });
}
