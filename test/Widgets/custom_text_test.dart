import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:movixapp/Widgets/custom_text.dart';

void main() {
  group('CustomText', () {
    testWidgets('displays text with custom properties', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: CustomText(
              text: 'Hello Movix',
              color: Colors.red,
              size: 24,
              weight: FontWeight.bold,
              textAlign: TextAlign.left,
              fontFamily: 'JakartaSans',
              overflow: TextOverflow.ellipsis,
              maxLines: 2,
              height: 1.5,
            ),
          ),
        ),
      );

      final textFinder = find.text('Hello Movix');
      expect(textFinder, findsOneWidget);

      final Text textWidget = tester.widget(textFinder);
      expect(textWidget.style?.color, Colors.red);
      expect(textWidget.style?.fontSize, 24);
      expect(textWidget.style?.fontWeight, FontWeight.bold);
      expect(textWidget.style?.fontFamily, 'JakartaSans');
      expect(textWidget.textAlign, TextAlign.left);
      expect(textWidget.overflow, TextOverflow.ellipsis);
      expect(textWidget.maxLines, 2);
    });
  });
}
