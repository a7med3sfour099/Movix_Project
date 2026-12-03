import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:movixapp/features/profile/Widgets/profile_section.dart';

void main() {
  group('ProfileSection', () {
    testWidgets('displays the section title', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: ProfileSection(title: 'Watchlist', cards: []),
          ),
        ),
      );

      expect(find.text('Watchlist'), findsOneWidget);
    });

    testWidgets('displays every supplied card', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: ProfileSection(
              title: 'Favorites',
              cards: [Text('Movie favorites'), Text('TV favorites')],
            ),
          ),
        ),
      );

      expect(find.text('Movie favorites'), findsOneWidget);
      expect(find.text('TV favorites'), findsOneWidget);
    });
  });
}
