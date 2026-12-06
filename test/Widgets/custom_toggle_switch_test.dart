import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:movixapp/Widgets/custom_toggle_switch.dart';

void main() {
  group('AppToggleSwitch', () {
    testWidgets('renders on and off states and triggers onChanged', (
      tester,
    ) async {
      bool currentValue = false;

      Widget buildWidget() {
        return MaterialApp(
          home: Scaffold(
            body: AppToggleSwitch(
              value: currentValue,
              onChanged: (value) {
                currentValue = value;
              },
            ),
          ),
        );
      }

      await tester.pumpWidget(buildWidget());

      expect(currentValue, isFalse);

      await tester.tap(find.byType(AppToggleSwitch));
      expect(currentValue, isTrue);

      await tester.pumpWidget(buildWidget());

      await tester.tap(find.byType(AppToggleSwitch));
      expect(currentValue, isFalse);

      await tester.pumpWidget(buildWidget());
    });
  });
}
