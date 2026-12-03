import 'package:flutter_test/flutter_test.dart';
import 'package:movixapp/features/calendar/data/reminder_item.dart';

void main() {
  final item = ReminderItem(
    id: 'reminder-1',
    category: 'MOVIE PREMIERE',
    title: 'Example',
    subtitle: 'Scheduled premiere',
    time: '8:30 PM',
    posterUrl: '',
    date: DateTime(2026, 12, 4),
  );

  group('ReminderItem', () {
    test('uses the default repeat and enabled values', () {
      expect(item.repeat, 'none');
      expect(item.isEnabled, isTrue);
      expect(item.mediaId, isNull);
      expect(item.mediaType, isNull);
    });

    test('copyWith updates selected fields and preserves the rest', () {
      final updated = item.copyWith(
        title: 'Updated',
        isEnabled: false,
        repeat: 'weekly',
      );

      expect(updated.title, 'Updated');
      expect(updated.isEnabled, isFalse);
      expect(updated.repeat, 'weekly');
      expect(updated.id, item.id);
      expect(updated.date, item.date);
    });
  });
}
