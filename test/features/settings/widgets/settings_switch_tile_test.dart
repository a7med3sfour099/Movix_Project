import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:movixapp/Widgets/custom_toggle_switch.dart';
import 'package:movixapp/features/settings/widgets/settings_switch_tile.dart';

void main() {
  Widget createWidget({
    String title = 'Notifications',
    bool value = false,
    ValueChanged<bool>? onChanged,
  }) {
    return MaterialApp(
      home: Scaffold(
        body: SettingsSwitchTile(
          title: title,
          value: value,
          onChanged: onChanged ?? (_) {},
        ),
      ),
    );
  }

  group('SettingsSwitchTile', () {
    testWidgets('displays the title', (tester) async {
      await tester.pumpWidget(createWidget());

      expect(find.text('Notifications'), findsOneWidget);
    });

    testWidgets('displays the toggle switch', (tester) async {
      await tester.pumpWidget(createWidget());

      expect(find.byType(AppToggleSwitch), findsOneWidget);
    });

    testWidgets('passes the current value to the toggle switch', (
      tester,
    ) async {
      await tester.pumpWidget(createWidget(value: true));

      final toggle = tester.widget<AppToggleSwitch>(
        find.byType(AppToggleSwitch),
      );

      expect(toggle.value, isTrue);
    });

    testWidgets('calls onChanged with opposite value when tile is tapped', (
      tester,
    ) async {
      bool? changedValue;

      await tester.pumpWidget(
        createWidget(value: false, onChanged: (value) => changedValue = value),
      );

      await tester.tap(find.text('Notifications'));

      expect(changedValue, isTrue);
    });

    testWidgets('calls onChanged when toggle is tapped', (tester) async {
      bool? changedValue;

      await tester.pumpWidget(
        createWidget(value: false, onChanged: (value) => changedValue = value),
      );

      await tester.tap(find.byType(AppToggleSwitch));

      expect(changedValue, isTrue);
    });
  });
}
