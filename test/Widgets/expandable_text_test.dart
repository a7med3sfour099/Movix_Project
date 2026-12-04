import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:movixapp/Widgets/expandable_text.dart';

void main() {
  group('ExpandableText', () {
    testWidgets('renders text content', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: ExpandableText(
              text: 'Short overview text.',
            ),
          ),
        ),
      );

      expect(find.text('Short overview text.'), findsOneWidget);
    });

    testWidgets('shows Read More and toggles to Show Less when text overflows', (tester) async {
      final longText = 'Line\n' * 20;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: SizedBox(
                width: 200,
                child: ExpandableText(
                  text: longText,
                  collapsedLines: 2,
                ),
              ),
            ),
          ),
        ),
      );

      expect(find.text('Read More'), findsOneWidget);

      await tester.tap(find.text('Read More'));
      await tester.pumpAndSettle();

      expect(find.text('Show Less'), findsOneWidget);

      await tester.tap(find.text('Show Less'));
      await tester.pumpAndSettle();

      expect(find.text('Read More'), findsOneWidget);
    });
  });
}
