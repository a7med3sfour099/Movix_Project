import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:movixapp/features/home/widgets/hero_rating.dart';

void main() {
  group('HeroRatingBadge', () {
    testWidgets('displays the provided rating', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(body: HeroRatingBadge(rating: '4.5')),
        ),
      );

      expect(find.text('4.5'), findsOneWidget);
    });

    testWidgets('displays the star icon', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(body: HeroRatingBadge(rating: '4.0')),
        ),
      );

      expect(find.byIcon(Symbols.star), findsOneWidget);
    });

    testWidgets('handles NR rating', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(body: HeroRatingBadge(rating: 'NR')),
        ),
      );

      expect(find.text('NR'), findsOneWidget);
    });

    testWidgets('renders rating inside a container', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(body: HeroRatingBadge(rating: '3.5')),
        ),
      );

      expect(find.byType(HeroRatingBadge), findsOneWidget);
      expect(find.byType(Container), findsWidgets);
    });
  });
}
