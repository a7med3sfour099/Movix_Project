import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:movixapp/Widgets/custom_toggle_switch.dart';

void main() {
  group('AppToggleSwitch', () {
    testWidgets('renders on and off states and triggers onChanged', (tester) async {
      bool currentValue = false;

      await tester.pumpWidget(
        StatefulBuilder(
          builder: (context, setState) {
            return MaterialApp(
              home: Scaffold(
                body: AppToggleSwitch(
                  value: currentValue,
                  onChanged: (val) {
                    setState(() {
                      currentValue = val;
                    });
                  },
                ),
              ),
            );
          },
        ),
      );

      expect(currentValue, isFalse);

      await tester.tap(find.byType(AppToggleSwitch));
      await tester.pumpAndSettle();

      expect(currentValue, isTrue);

      await tester.tap(find.byType(AppToggleSwitch));
      await tester.pumpAndSettle();

      expect(currentValue, isFalse);
    });
  });
}
