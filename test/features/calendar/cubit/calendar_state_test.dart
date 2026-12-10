import 'package:flutter_test/flutter_test.dart';
import 'package:movixapp/features/calendar/cubit/calendar_state.dart';
import 'package:movixapp/features/calendar/data/reminder_item.dart';

void main() {
  final reminder = ReminderItem(
    id: '1',
    category: 'Movie',
    title: 'Example',
    subtitle: 'Reminder',
    time: '9:00 AM',
    posterUrl: '',
    date: DateTime(2026, 5, 1),
  );
  final date = DateTime(2026, 5, 10);

  group('CalendarState', () {
    test('stores provided dates and defaults reminders to empty', () {
      final state = CalendarState(selectedDate: date, currentMonth: date);

      expect(state.selectedDate, date);
      expect(state.currentMonth, date);
      expect(state.reminders, isEmpty);
      expect(state.error, isNull);
    });

    test('copyWith updates values and preserves omitted fields', () {
      final state = CalendarState(
        selectedDate: date,
        currentMonth: date,
        reminders: [reminder],
        error: CalendarErrorMessage.failedToLoadReminders,
      );
      final updated = state.copyWith(selectedDate: DateTime(2026, 5, 11));

      expect(updated.selectedDate, DateTime(2026, 5, 11));
      expect(updated.currentMonth, date);
      expect(updated.reminders, [reminder]);
      expect(updated.error, CalendarErrorMessage.failedToLoadReminders);
    });

    test('clearError removes existing error', () {
      final state = CalendarState(
        selectedDate: date,
        currentMonth: date,
        error: CalendarErrorMessage.failedToLoadReminders,
      );

      expect(state.copyWith(clearError: true).error, isNull);
    });
  });
}
