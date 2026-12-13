import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:movixapp/features/home/data/media_item.dart';
import 'package:movixapp/features/home/widgets/media_card.dart';
import 'package:movixapp/features/home/widgets/media_card_grid.dart';
import 'package:movixapp/l10n/app_localizations.dart';

void main() {
  final items = [
    MediaItem(
      id: 1,
      title: 'Interstellar',
      year: '2014',
      date: '2014-11-07',
      type: 'movie',
      rating: '8.7',
    ),
    MediaItem(
      id: 2,
      title: 'Inception',
      year: '2010',
      date: '2010-07-16',
      type: 'movie',
      rating: '8.8',
    ),
    MediaItem(
      id: 3,
      title: 'Breaking Bad',
      year: '2008',
      date: '2008-01-20',
      type: 'tv',
      rating: '9.5',
    ),
  ];

  Widget createWidget({
    required List<MediaItem> testItems,
    String emptyMessage = 'Nothing here yet',
  }) {
    return MaterialApp(
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: SingleChildScrollView(
          child: MediaCardGrid(items: testItems, emptyMessage: emptyMessage),
        ),
      ),
    );
  }

  group('MediaCardGrid', () {
    testWidgets('displays empty message when items list is empty', (
      tester,
    ) async {
      await tester.pumpWidget(createWidget(testItems: []));

      expect(find.text('Nothing here yet'), findsOneWidget);
      expect(find.byType(GridView), findsNothing);
    });

    testWidgets('displays custom empty message', (tester) async {
      await tester.pumpWidget(
        createWidget(testItems: [], emptyMessage: 'No movies available'),
      );

      expect(find.text('No movies available'), findsOneWidget);
    });

    testWidgets('displays media cards for all items', (tester) async {
      await tester.pumpWidget(createWidget(testItems: items));

      expect(find.byType(MediaCard), findsNWidgets(3));
      expect(find.text('Interstellar'), findsOneWidget);
      expect(find.text('Inception'), findsOneWidget);
      expect(find.text('Breaking Bad'), findsOneWidget);
    });

    testWidgets('uses a two-column grid', (tester) async {
      await tester.pumpWidget(createWidget(testItems: items));

      final grid = tester.widget<GridView>(find.byType(GridView));

      final delegate =
          grid.gridDelegate as SliverGridDelegateWithFixedCrossAxisCount;

      expect(delegate.crossAxisCount, 2);
      expect(delegate.crossAxisSpacing, 12);
      expect(delegate.mainAxisSpacing, 16);
    });

    testWidgets('grid is shrink-wrapped and not independently scrollable', (
      tester,
    ) async {
      await tester.pumpWidget(createWidget(testItems: items));

      final grid = tester.widget<GridView>(find.byType(GridView));

      expect(grid.shrinkWrap, isTrue);
      expect(grid.physics, isA<NeverScrollableScrollPhysics>());
    });
  });
}
