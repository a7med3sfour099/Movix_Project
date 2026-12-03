import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:movixapp/features/profile/Widgets/profile_stats_card.dart';

void main() {
  group('ProfileStatCard', () {
    testWidgets('displays title, count, subtitle, and icon', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Row(
              children: [
                ProfileStatCard(
                  title: 'Favorite Movies',
                  icon: Icons.movie_outlined,
                  count: '12',
                  subtitle: 'Movies',
                ),
              ],
            ),
          ),
        ),
      );

      expect(find.text('Favorite Movies'), findsOneWidget);
      expect(find.text('12'), findsOneWidget);
      expect(find.text('Movies'), findsOneWidget);
      expect(find.byIcon(Icons.movie_outlined), findsOneWidget);
    });

    testWidgets('calls onTap when tapped', (tester) async {
      var tapped = false;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Row(
              children: [
                ProfileStatCard(
                  title: 'Watched',
                  icon: Icons.history,
                  count: '5',
                  subtitle: 'Items',
                  onTap: () => tapped = true,
                ),
              ],
            ),
          ),
        ),
      );

      await tester.tap(find.byType(ProfileStatCard));
      await tester.pump();

      expect(tapped, isTrue);
    });

    testWidgets('renders without an onTap callback', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Row(
              children: [
                ProfileStatCard(
                  title: 'Watchlist',
                  icon: Icons.bookmark_border,
                  count: '8',
                  subtitle: 'Saved',
                ),
              ],
            ),
          ),
        ),
      );

      expect(find.byType(ProfileStatCard), findsOneWidget);
    });
  });
}
