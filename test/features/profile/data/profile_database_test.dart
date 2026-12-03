import 'package:flutter_test/flutter_test.dart';
import 'package:movixapp/features/calendar/data/reminder_item.dart';
import 'package:movixapp/features/home/data/media_item.dart';
import 'package:movixapp/features/profile/data/profile_database.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  group('ProfileDatabase', () {
    test('saves and loads library favorites and watchlist', () async {
      final database = ProfileDatabase();
      final favorite = MediaItem(
        id: 1,
        title: 'Favorite',
        year: '2024',
        date: '2024-01-01',
        type: 'movie',
        rating: '8.0',
        image: null,
      );
      final show = MediaItem(
        id: 2,
        title: 'Show',
        year: '2023',
        date: '2023-01-01',
        type: 'tv',
        rating: '7.5',
        image: null,
      );

      await database.saveLibrary('user-1', [favorite], [show]);
      final result = await database.getLibrary('user-1');

      expect(result.favorites, hasLength(1));
      expect(result.favorites.first.id, 1);
      expect(result.watchlist, hasLength(1));
      expect(result.watchlist.first.type, 'tv');

      final db = await database.openMyDatabase();
      await db.close();
    });

    test('library save replaces the previous category data', () async {
      final database = ProfileDatabase();
      await database.saveLibrary('user-2', [
        MediaItem(
          id: 10,
          title: 'Old',
          year: '',
          date: '',
          type: 'movie',
          rating: '0',
        ),
      ], []);
      await database.saveLibrary('user-2', [], []);

      final result = await database.getLibrary('user-2');

      expect(result.favorites, isEmpty);
      expect(result.watchlist, isEmpty);
    });

    test('saves and loads reminders', () async {
      final database = ProfileDatabase();
      final reminder = ReminderItem(
        id: 'r1',
        category: 'Movie',
        title: 'Reminder',
        subtitle: 'Watch now',
        time: '12:00',
        posterUrl: '',
        date: DateTime(2026, 12, 3),
        repeat: 'none',
        isEnabled: true,
        mediaId: 10,
        mediaType: 'movie',
      );

      await database.saveReminders('user-3', [reminder]);
      final result = await database.getReminders('user-3');

      expect(result, hasLength(1));
      expect(result.first.id, 'r1');
      expect(result.first.title, 'Reminder');
      expect(result.first.isEnabled, isTrue);
    });
  });
}
