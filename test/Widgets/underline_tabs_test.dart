import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:movixapp/Widgets/underline_tabs.dart';

void main() {
  group('UnderlineTabs', () {
    testWidgets('renders tabs, count pills, and handles tap', (tester) async {
      int selected = 0;

      await tester.pumpWidget(
        StatefulBuilder(
          builder: (context, setState) {
            return MaterialApp(
              home: Scaffold(
                body: UnderlineTabs(
                  tabs: const ['Movies', 'TV Shows'],
                  counts: const [12, 5],
                  selectedIndex: selected,
                  onTap: (index) {
                    setState(() {
                      selected = index;
                    });
                  },
                ),
              ),
            );
          },
        ),
      );

      expect(find.text('Movies'), findsOneWidget);
      expect(find.text('TV Shows'), findsOneWidget);
      expect(find.text('12'), findsOneWidget);
      expect(find.text('5'), findsOneWidget);

      await tester.tap(find.text('TV Shows'));
      await tester.pumpAndSettle();

      expect(selected, 1);
    });
  });
}
