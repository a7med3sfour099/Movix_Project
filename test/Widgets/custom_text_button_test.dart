import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:movixapp/Widgets/custom_text_button.dart';

void main() {
  group('CustomTextButton', () {
    testWidgets('renders text and handles tap callback', (tester) async {
      bool pressed = false;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CustomTextButton(
              text: 'Forgot Password?',
              color: Colors.blue,
              size: 14,
              weight: FontWeight.w600,
              onPressed: () {
                pressed = true;
              },
            ),
          ),
        ),
      );

      expect(find.text('Forgot Password?'), findsOneWidget);

      await tester.tap(find.text('Forgot Password?'));
      await tester.pump();

      expect(pressed, isTrue);
    });
  });
}
