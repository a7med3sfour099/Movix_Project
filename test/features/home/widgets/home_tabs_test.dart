import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:movixapp/features/home/widgets/home_tabs.dart';

void main() {
  group('HomeTabs', () {
    testWidgets('displays all provided tabs', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: HomeTabs(
              tabs: const ['Movies', 'TV Shows', 'People'],
              selectedIndex: 0,
              onTap: (_) {},
            ),
          ),
        ),
      );

      expect(find.text('Movies'), findsOneWidget);
      expect(find.text('TV Shows'), findsOneWidget);
      expect(find.text('People'), findsOneWidget);
    });

    testWidgets('calls onTap with the tapped tab index', (tester) async {
      int? selectedIndex;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: HomeTabs(
              tabs: const ['Movies', 'TV Shows', 'People'],
              selectedIndex: 0,
              onTap: (index) => selectedIndex = index,
            ),
          ),
        ),
      );

      await tester.tap(find.text('TV Shows'));
      await tester.pump();

      expect(selectedIndex, 1);
    });

    testWidgets('displays selected tab correctly', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: HomeTabs(
              tabs: const ['Movies', 'TV Shows'],
              selectedIndex: 1,
              onTap: (_) {},
            ),
          ),
        ),
      );

      final text = tester.widget<Text>(find.text('TV Shows'));

      expect(text.style?.fontWeight, FontWeight.w600);
    });

    testWidgets('handles empty tabs list', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: HomeTabs(tabs: const [], selectedIndex: 0, onTap: (_) {}),
          ),
        ),
      );

      expect(find.byType(HomeTabs), findsOneWidget);
    });
  });
}
