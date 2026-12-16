import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:movixapp/core/bottom_bar.dart';

void main() {
  group('BottomBar', () {
    test('should contain four navigation icons', () {
      expect(BottomBar.icons, hasLength(4));
    });

    test('navigation icons should be unique', () {
      expect(BottomBar.icons.toSet().length, BottomBar.icons.length);
    });

    testWidgets('should build an offline navigation item', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Row(
              children: [
                Builder(
                  builder: (context) => const BottomBar().buildItem(
                    context,
                    0,
                    0,
                    true,
                    'Discover',
                  ),
                ),
              ],
            ),
          ),
        ),
      );

      expect(find.text('Discover'), findsOneWidget);
      expect(find.byType(InkWell), findsOneWidget);

      final inkWell = tester.widget<InkWell>(find.byType(InkWell));

      expect(inkWell.onTap, isNull);
    });

    testWidgets('should enable navigation item when online', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Row(
              children: [
                Builder(
                  builder: (context) => const BottomBar().buildItem(
                    context,
                    1,
                    1,
                    false,
                    'Search',
                  ),
                ),
              ],
            ),
          ),
        ),
      );

      expect(find.text('Search'), findsOneWidget);

      final inkWell = tester.widget<InkWell>(find.byType(InkWell));

      expect(inkWell.onTap, isNotNull);
    });

    testWidgets('should display an unselected navigation item', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Row(
              children: [
                Builder(
                  builder: (context) => const BottomBar().buildItem(
                    context,
                    1,
                    0,
                    false,
                    'Search',
                  ),
                ),
              ],
            ),
          ),
        ),
      );

      expect(find.text('Search'), findsOneWidget);
      expect(find.byType(AnimatedScale), findsOneWidget);

      final scale = tester.widget<AnimatedScale>(find.byType(AnimatedScale));

      expect(scale.scale, 1.0);
    });
  });
}
