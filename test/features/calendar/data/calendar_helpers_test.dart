import 'package:flutter_test/flutter_test.dart';
import 'package:movixapp/features/calendar/data/calendar_helpers.dart';
import 'package:movixapp/features/calendar/data/reminder_item.dart';

ReminderItem reminder(
  DateTime date, {
  String repeat = 'none',
  bool enabled = true,
}) {
  return ReminderItem(
    id: '${date.millisecondsSinceEpoch}-$repeat',
    category: 'Movie',
    title: 'Reminder',
    subtitle: 'Watch',
    time: '8:00 PM',
    posterUrl: '',
    date: date,
    repeat: repeat,
    isEnabled: enabled,
  );
}

void main() {
  group('CalendarHelpers.calculateReminderDays', () {
    test('returns dates for one-time reminders in the selected month', () {
      final days = CalendarHelpers.calculateReminderDays(DateTime(2026, 5), [
        reminder(DateTime(2026, 5, 12, 19)),
      ]);

      expect(days, {12});
    });

    test('does not include other months or disabled reminders', () {
      final days = CalendarHelpers.calculateReminderDays(DateTime(2026, 5), [
        reminder(DateTime(2026, 4, 12)),
        reminder(DateTime(2026, 5, 13), enabled: false),
      ]);

      expect(days, isEmpty);
    });

    test('daily repeat marks dates from start day through month end', () {
      final days = CalendarHelpers.calculateReminderDays(DateTime(2026, 5), [
        reminder(DateTime(2026, 5, 29), repeat: 'daily'),
      ]);

      expect(days, {29, 30, 31});
    });

    test('weekly repeat matches weekday on and after the start date', () {
      final start = DateTime(2026, 5, 6);
      final days = CalendarHelpers.calculateReminderDays(DateTime(2026, 5), [
        reminder(start, repeat: 'weekly'),
      ]);

      expect(days, {6, 13, 20, 27});
    });

    test('excludes repeats that start after the selected month', () {
      final days = CalendarHelpers.calculateReminderDays(DateTime(2026, 5), [
        reminder(DateTime(2026, 6, 1), repeat: 'daily'),
      ]);

      expect(days, isEmpty);
    });
  });
}
