import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:movixapp/Widgets/section_title.dart';

void main() {
  group('SectionTitle', () {
    testWidgets('renders title', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SectionTitle(
              title: 'Trending Movies',
            ),
          ),
        ),
      );

      expect(find.text('Trending Movies'), findsOneWidget);
      expect(find.textContaining('\u2192'), findsNothing);
    });

    testWidgets('renders action text and triggers onAction callback', (tester) async {
      bool actionPressed = false;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SectionTitle(
              title: 'Trending Movies',
              actionText: 'See All',
              onAction: () => actionPressed = true,
            ),
          ),
        ),
      );

      expect(find.text('See All  \u2192'), findsOneWidget);

      await tester.tap(find.text('See All  \u2192'));
      await tester.pump();

      expect(actionPressed, isTrue);
    });
  });
}
