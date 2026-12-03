import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:movixapp/features/home/data/media_item.dart';
import 'package:movixapp/features/library/widgets/history_card_widget.dart';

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
      expect(find.text('Add to favorite'), findsOneWidget);
    });

    testWidgets('shows In favorite when already favorited', (tester) async {
      await tester.pumpWidget(buildCard(isFavorite: true));
      expect(find.text('In favorite'), findsOneWidget);
    });

    testWidgets('calls onFavorite', (tester) async {
      var called = false;
      await tester.pumpWidget(buildCard(onFavorite: () => called = true));

      await tester.tap(find.text('Add to favorite'));
      await tester.pump();

      expect(called, isTrue);
    });
  });
}
