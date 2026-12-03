import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:movixapp/features/auth/widgets/password_req.dart';

void main() {
  Widget createWidget({
    String text = 'At least 8 characters',
    bool isChecked = false,
  }) {
    return MaterialApp(
      home: Scaffold(
        body: PasswordRequirement(text: text, isChecked: isChecked),
      ),
    );
  }

  group('PasswordRequirement', () {
    testWidgets('displays the requirement text', (tester) async {
      await tester.pumpWidget(createWidget());

      expect(find.text('At least 8 characters'), findsOneWidget);
    });

    testWidgets('checkbox is unchecked by default', (tester) async {
      await tester.pumpWidget(createWidget());

      final checkbox = tester.widget<Checkbox>(find.byType(Checkbox));

      expect(checkbox.value, isFalse);
    });

    testWidgets('checkbox is checked when isChecked is true', (tester) async {
      await tester.pumpWidget(createWidget(isChecked: true));

      final checkbox = tester.widget<Checkbox>(find.byType(Checkbox));

      expect(checkbox.value, isTrue);
    });

    testWidgets('checkbox is unchecked when isChecked is false', (
      tester,
    ) async {
      await tester.pumpWidget(createWidget(isChecked: false));

      final checkbox = tester.widget<Checkbox>(find.byType(Checkbox));

      expect(checkbox.value, isFalse);
    });
  });
}
