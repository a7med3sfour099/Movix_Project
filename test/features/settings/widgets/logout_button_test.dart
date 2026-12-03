import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:movixapp/features/settings/widgets/logout_button.dart';

void main() {
  Widget createWidget({VoidCallback? onPressed}) {
    return MaterialApp(
      home: Scaffold(
        body: Center(child: LogoutButton(onPressed: onPressed)),
      ),
    );
  }

  group('LogoutButton', () {
    testWidgets('displays the logout text', (tester) async {
      await tester.pumpWidget(createWidget());

      expect(find.text('LOG OUT'), findsOneWidget);
    });

    testWidgets('displays an OutlinedButton', (tester) async {
      await tester.pumpWidget(createWidget());

      expect(find.byType(OutlinedButton), findsOneWidget);
    });

    testWidgets('calls onPressed when tapped', (tester) async {
      bool wasPressed = false;

      await tester.pumpWidget(createWidget(onPressed: () => wasPressed = true));

      await tester.tap(find.byType(OutlinedButton));

      expect(wasPressed, isTrue);
    });

    testWidgets('does not trigger callback when onPressed is null', (
      tester,
    ) async {
      await tester.pumpWidget(createWidget());

      final button = tester.widget<OutlinedButton>(find.byType(OutlinedButton));

      expect(button.onPressed, isNull);
    });
  });
}
