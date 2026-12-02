import 'package:movixapp/features/calendar/data/reminder_item.dart';

class CalendarHelpers {
  CalendarHelpers._(); // Skip instantiation

  static Set<int> calculateReminderDays(
    DateTime currentMonth,
    List<ReminderItem> reminders,
  ) {
    final days = <int>{};
    final lastDayOfMonth = DateTime(
      currentMonth.year,
      currentMonth.month + 1,
      0,
    );

    for (final r in reminders) {
      if (!r.isEnabled) continue;

      final startDate = DateTime(r.date.year, r.date.month, r.date.day);

      if (r.repeat == 'none') {
        if (r.date.year == currentMonth.year &&
            r.date.month == currentMonth.month) {
          days.add(r.date.day);
        }
      } else if (r.repeat == 'daily') {
        for (var day = 1; day <= lastDayOfMonth.day; day++) {
          final d = DateTime(currentMonth.year, currentMonth.month, day);
          if (!d.isBefore(startDate)) {
            days.add(day);
          }
        }
      } else if (r.repeat == 'weekly') {
        for (var day = 1; day <= lastDayOfMonth.day; day++) {
          final d = DateTime(currentMonth.year, currentMonth.month, day);
          if (d.weekday == startDate.weekday && !d.isBefore(startDate)) {
            days.add(day);
          }
        }
      }
    }
    return days;
  }
}
