import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:movixapp/Widgets/custom_outlined_button.dart';

void main() {
  group('CustomOutlinedButton', () {
    testWidgets('displays text and handles onPressed', (tester) async {
      bool pressed = false;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CustomOutlinedButton(
              text: 'Cancel',
              onPressed: () {
                pressed = true;
              },
            ),
          ),
        ),
      );

      expect(find.text('Cancel'), findsOneWidget);
      await tester.tap(find.text('Cancel'));
      await tester.pump();

      expect(pressed, isTrue);
    });

    testWidgets('displays loading indicator when isLoading is true', (tester) async {
      bool pressed = false;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CustomOutlinedButton(
              text: 'Cancel',
              isLoading: true,
              onPressed: () {
                pressed = true;
              },
            ),
          ),
        ),
      );

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('Cancel'), findsNothing);

      await tester.tap(find.byType(CustomOutlinedButton));
      await tester.pump();

      expect(pressed, isFalse);
    });

    testWidgets('renders custom child when provided', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: CustomOutlinedButton(
              text: 'Text',
              child: Text('Custom Outlined Child'),
            ),
          ),
        ),
      );

      expect(find.text('Custom Outlined Child'), findsOneWidget);
    });
  });
}
