import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:movixapp/features/home/data/media_item.dart';
import 'package:movixapp/features/library/widgets/history_card_widget.dart';
import 'package:movixapp/l10n/app_localizations.dart';

void main() {
  final item = MediaItem(
    id: 1,
    title: 'Watched Movie',
    year: '2025',
    date: '2025-03-10',
    type: 'movie',
    rating: '9.1',
  );

  Widget buildCard({bool isFavorite = false, VoidCallback? onFavorite}) {
    return MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: SizedBox(
          width: 200,
          height: 500,
          child: HistoryCard(
            item: item,
            isFavorite: isFavorite,
            onDelete: () {},
            onFavorite: onFavorite ?? () {},
          ),
        ),
      ),
    );
  }

  group('HistoryCard', () {
    testWidgets('displays title, year, and rating', (tester) async {
      await tester.pumpWidget(buildCard());

      expect(find.text('Watched Movie'), findsOneWidget);
      expect(find.text('2025'), findsOneWidget);
      expect(find.text('9.1'), findsOneWidget);
    });

    testWidgets('shows Add to favorite when not favorited', (tester) async {
      await tester.pumpWidget(buildCard());
      final l10n = AppLocalizations.of(
        tester.element(find.byType(HistoryCard)),
      )!;
      expect(find.text(l10n.addToFavorites), findsOneWidget);
    });

    testWidgets('shows In favorite when already favorited', (tester) async {
      await tester.pumpWidget(buildCard(isFavorite: true));
      final l10n = AppLocalizations.of(
        tester.element(find.byType(HistoryCard)),
      )!;
      expect(find.text(l10n.inFavorites), findsOneWidget);
    });

    testWidgets('calls onFavorite', (tester) async {
      bool wasFavoriteCalled = false;

      await tester.pumpWidget(
        buildCard(
          onFavorite: () {
            wasFavoriteCalled = true;
          },
        ),
      );

      final l10n = AppLocalizations.of(
        tester.element(find.byType(HistoryCard)),
      )!;

      await tester.tap(find.text(l10n.addToFavorites));

      expect(wasFavoriteCalled, isTrue);
    });
  });
}
