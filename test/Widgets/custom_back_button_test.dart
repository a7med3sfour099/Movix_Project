import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:movixapp/Widgets/custom_back_button.dart';

void main() {
  group('CustomBackButton', () {
    testWidgets('renders back arrow icon', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: CustomBackButton(),
          ),
        ),
      );

      expect(find.byIcon(Icons.arrow_back), findsOneWidget);
    });

    testWidgets('executes custom onPressed when provided', (tester) async {
      bool pressed = false;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CustomBackButton(
              onPressed: () {
                pressed = true;
              },
            ),
          ),
        ),
      );

      await tester.tap(find.byType(CustomBackButton));
      await tester.pump();

      expect(pressed, isTrue);
    });

    testWidgets('pops navigator when onPressed is null', (tester) async {
      final navKey = GlobalKey<NavigatorState>();

      await tester.pumpWidget(
        MaterialApp(
          navigatorKey: navKey,
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const Scaffold(
                        body: CustomBackButton(),
                      ),
                    ),
                  );
                },
                child: const Text('Go to Detail'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Go to Detail'));
      await tester.pumpAndSettle();

      expect(find.byType(CustomBackButton), findsOneWidget);

      await tester.tap(find.byType(CustomBackButton));
      await tester.pumpAndSettle();

      expect(find.byType(CustomBackButton), findsNothing);
      expect(find.text('Go to Detail'), findsOneWidget);
    });
  });
}
