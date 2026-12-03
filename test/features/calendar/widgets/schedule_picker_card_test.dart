import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:movixapp/features/calendar/widgets/schedule_picker_card.dart';

void main() {
  group('SchedulePickerCard', () {
    testWidgets('displays the provided schedule text', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SchedulePickerCard(
              text: '12/25/2026',
              isSelected: true,
              onTap: _noop,
            ),
          ),
        ),
      );

      expect(find.text('12/25/2026'), findsOneWidget);
    });

    testWidgets('calls onTap', (tester) async {
      var tapped = false;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SchedulePickerCard(
              text: 'Enter a time',
              isSelected: false,
              onTap: () => tapped = true,
            ),
          ),
        ),
      );

      await tester.tap(find.text('Enter a time'));

      expect(tapped, isTrue);
    });
  });
}

void _noop() {}
