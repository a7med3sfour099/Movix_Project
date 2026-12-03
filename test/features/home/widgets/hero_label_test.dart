import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:movixapp/features/home/widgets/hero_label.dart';

void main() {
  group('HeroGenreLabel', () {
    testWidgets('displays genre text', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(body: HeroGenreLabel(genre: 'Action')),
        ),
      );

      expect(find.text('Action'), findsOneWidget);
    });

    testWidgets('displays empty genre', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(body: HeroGenreLabel(genre: '')),
        ),
      );

      expect(find.byType(HeroGenreLabel), findsOneWidget);
      expect(find.text(''), findsOneWidget);
    });

    testWidgets('limits text to one line', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: HeroGenreLabel(genre: 'Action Adventure Science Fiction'),
          ),
        ),
      );

      final text = tester.widget<Text>(
        find.text('Action Adventure Science Fiction'),
      );

      expect(text.maxLines, 1);
      expect(text.overflow, TextOverflow.ellipsis);
    });

    testWidgets('applies maximum width constraint', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(body: HeroGenreLabel(genre: 'Action')),
        ),
      );

      final container = tester.widget<Container>(
        find.descendant(
          of: find.byType(HeroGenreLabel),
          matching: find.byType(Container),
        ),
      );

      expect(container.constraints?.maxWidth, 140);
    });
  });
}
