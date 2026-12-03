import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:movixapp/features/calendar/widgets/selected_media_card.dart';
import 'package:movixapp/features/search/data/search_result.dart';

void main() {
  testWidgets('displays selected movie data and rating on five-point scale', (
    tester,
  ) async {
    const media = SearchResult(
      id: 1,
      type: 'movie',
      title: 'Selected Film',
      date: '2024-10-12',
      year: 2024,
      rating: 8,
      genreIds: [],
    );
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: SelectedMediaCard(media: media)),
      ),
    );

    expect(find.text('Selected Film'), findsOneWidget);
    expect(find.text('2024'), findsOneWidget);
    expect(find.text('Movie'), findsOneWidget);
    expect(find.text('4.0'), findsOneWidget);
  });
}
