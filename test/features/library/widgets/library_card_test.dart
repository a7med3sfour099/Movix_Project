import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:movixapp/features/home/data/media_item.dart';
import 'package:movixapp/features/library/widgets/library_card_widget.dart';
import 'package:movixapp/l10n/app_localizations.dart';

void main() {
  final item = MediaItem(
    id: 1,
    title: 'Test Movie',
    year: '2026',
    date: '2026-01-01',
    type: 'movie',
    rating: '8.4',
  );

  Widget buildCard({
    bool isFavoriteTab = true,
    bool isWatched = false,
    bool isInWatchlist = false,
    VoidCallback? onTap,
    VoidCallback? onDelete,
    VoidCallback? onToggleHistory,
    VoidCallback? onToggleWatchlist,
  }) {
    return MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: SizedBox(
          width: 200,
          height: 500,
          child: LibraryCard(
            item: item,
            isFavoriteTab: isFavoriteTab,
            isWatched: isWatched,
            isInWatchlist: isInWatchlist,
            onTap: onTap ?? () {},
            onDelete: onDelete ?? () {},
            onToggleHistory: onToggleHistory ?? () {},
            onToggleWatchlist: onToggleWatchlist ?? () {},
          ),
        ),
      ),
    );
  }

  group('LibraryCard', () {
    testWidgets('displays title, year, and rating', (tester) async {
      await tester.pumpWidget(buildCard());

      expect(find.text('Test Movie'), findsOneWidget);
      expect(find.text('2026'), findsOneWidget);
      expect(find.text('8.4'), findsOneWidget);
    });

    testWidgets('shows Add to history for unwatched item', (tester) async {
      await tester.pumpWidget(buildCard());
      final l10n = AppLocalizations.of(
        tester.element(find.byType(LibraryCard)),
      )!;

      expect(find.text(l10n.addToHistory), findsOneWidget);
    });

    testWidgets('shows In history for watched item', (tester) async {
      await tester.pumpWidget(buildCard(isWatched: true));
      final l10n = AppLocalizations.of(
        tester.element(find.byType(LibraryCard)),
      )!;

      expect(find.text(l10n.inHistory), findsOneWidget);
    });

    testWidgets('calls onTap and onToggleHistory', (tester) async {
      var tapped = false;
      var toggledHistory = false;
      await tester.pumpWidget(
        buildCard(
          onTap: () => tapped = true,
          onToggleHistory: () => toggledHistory = true,
        ),
      );

      await tester.tap(find.byType(LibraryCard));
      await tester.tap(find.text('Add to history'));
      await tester.pump();

      expect(tapped, isTrue);
      expect(toggledHistory, isTrue);
    });

    testWidgets('shows watchlist control only on favorite tab', (tester) async {
      await tester.pumpWidget(buildCard(isFavoriteTab: true));
      expect(find.byIcon(Symbols.bookmark), findsOneWidget);

      await tester.pumpWidget(buildCard(isFavoriteTab: false));
      expect(find.byIcon(Symbols.bookmark), findsNothing);
    });
  });
}
