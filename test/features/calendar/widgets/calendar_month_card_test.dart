import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:movixapp/features/calendar/widgets/calendar_month_card.dart';

void main() {
  Widget buildCard({
    ValueChanged<DateTime>? onSelectDate,
    VoidCallback? onPreviousMonth,
    VoidCallback? onNextMonth,
  }) {
    return MaterialApp(
      home: Scaffold(
        body: SingleChildScrollView(
          child: CalendarMonthCard(
            currentMonth: DateTime(2026, 5),
            selectedDate: DateTime(2026, 5, 12),
            reminderDays: const {12},
            onSelectDate: onSelectDate ?? (_) {},
            onPreviousMonth: onPreviousMonth ?? () {},
            onNextMonth: onNextMonth ?? () {},
          ),
        ),
      ),
    );
  }

  group('CalendarMonthCard', () {
    testWidgets('shows localized month, year, and week headings', (
      tester,
    ) async {
      await tester.pumpWidget(buildCard());

      final context = tester.element(find.byType(CalendarMonthCard));
      final localizations = MaterialLocalizations.of(context);

      final monthName = localizations.formatMonthYear(DateTime(2026, 5));

      expect(find.text(monthName), findsOneWidget);

      for (var index = 0; index < 7; index++) {
        final dayIndex = (localizations.firstDayOfWeekIndex + index) % 7;

        expect(find.text(localizations.narrowWeekdays[dayIndex]), findsWidgets);
      }
    });

    testWidgets('selects a date in the displayed month', (tester) async {
      DateTime? selected;

      await tester.pumpWidget(
        buildCard(onSelectDate: (date) => selected = date),
      );

      await tester.tap(find.text('12').first);

      expect(selected, DateTime(2026, 5, 12));
    });

    testWidgets('calls month navigation callbacks', (tester) async {
      var previous = false;
      var next = false;

      await tester.pumpWidget(
        buildCard(
          onPreviousMonth: () => previous = true,
          onNextMonth: () => next = true,
        ),
      );

      await tester.tap(find.byIcon(Icons.chevron_left_rounded));
      await tester.tap(find.byIcon(Icons.chevron_right_rounded));

      expect(previous, isTrue);
      expect(next, isTrue);
    });
  });
}
