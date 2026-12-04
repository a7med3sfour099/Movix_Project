import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:movixapp/Widgets/custom_elevated_button.dart';

void main() {
  group('CustomElevatedbutton', () {
    testWidgets('displays text and handles onPressed', (tester) async {
      bool pressed = false;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CustomElevatedbutton(
              text: 'Submit',
              onPressed: () {
                pressed = true;
              },
            ),
          ),
        ),
      );

      expect(find.text('Submit'), findsOneWidget);
      await tester.tap(find.text('Submit'));
      await tester.pump();

      expect(pressed, isTrue);
    });

    testWidgets('displays loading indicator when isLoading is true', (tester) async {
      bool pressed = false;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CustomElevatedbutton(
              text: 'Submit',
              isLoading: true,
              onPressed: () {
                pressed = true;
              },
            ),
          ),
        ),
      );

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('Submit'), findsNothing);

      await tester.tap(find.byType(CustomElevatedbutton));
      await tester.pump();

      expect(pressed, isFalse);
    });

    testWidgets('renders custom child when provided', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: CustomElevatedbutton(
              text: 'Fallback Text',
              child: Text('Custom Child'),
            ),
          ),
        ),
      );

      expect(find.text('Custom Child'), findsOneWidget);
      expect(find.text('Fallback Text'), findsNothing);
    });
  });
}
