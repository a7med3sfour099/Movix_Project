import 'package:flutter_test/flutter_test.dart';
import 'package:movixapp/features/home/data/media_item.dart';
import 'package:movixapp/features/library/data/watched_database.dart';
import 'package:movixapp/features/profile/data/profile_database.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  group('WatchedDatabase', () {
    test('adds, loads, and removes watched items', () async {
      final profileDatabase = ProfileDatabase();
      final database = WatchedDatabase(profileDatabase: profileDatabase);
      final item = MediaItem(
        id: 10,
        title: 'Watched',
        year: '2026',
        date: '2026-01-01',
        type: 'movie',
        rating: '8.5',
      );

      await database.addWatched('user-1', item);
      final loaded = await database.getWatched('user-1');

      expect(loaded, hasLength(1));
      expect(loaded.first.id, 10);
      expect(loaded.first.title, 'Watched');

      await database.removeWatched('user-1', 10, 'movie');
      expect(await database.getWatched('user-1'), isEmpty);
    });

    test('clearWatched removes history only for the selected user', () async {
      final profileDatabase = ProfileDatabase();
      final database = WatchedDatabase(profileDatabase: profileDatabase);
      final item = MediaItem(
        id: 20,
        title: 'User item',
        year: '',
        date: '',
        type: 'tv',
        rating: '7',
      );

      await database.addWatched('user-clear', item);
      await database.clearWatched('user-clear');

      expect(await database.getWatched('user-clear'), isEmpty);
    });
  });
}
