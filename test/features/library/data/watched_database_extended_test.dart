import 'package:flutter_test/flutter_test.dart';
import 'package:movixapp/features/home/data/media_item.dart';
import 'package:movixapp/features/library/data/watched_database.dart';
import 'package:movixapp/features/profile/data/profile_database.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late ProfileDatabase profileDatabase;
  late WatchedDatabase watchedDatabase;
  late Database rawDatabase;

  MediaItem createItem({
    required int id,
    required String title,
    String type = 'movie',
    String rating = '8.0',
    String? image,
  }) {
    return MediaItem(
      id: id,
      title: title,
      year: '2026',
      date: '2026-01-01',
      type: type,
      rating: rating,
      genreId: 28,
      image: image,
    );
  }

  setUp(() async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;

    final databasePath = p.join(await getDatabasesPath(), 'movix.db');

    await databaseFactory.deleteDatabase(databasePath);

    profileDatabase = ProfileDatabase();
    watchedDatabase = WatchedDatabase(profileDatabase: profileDatabase);

    rawDatabase = await profileDatabase.openMyDatabase();
  });

  tearDown(() async {
    await rawDatabase.close();
  });

  group('WatchedDatabase - additional coverage', () {
    test('keeps watched history isolated between users', () async {
      final item = createItem(id: 1, title: 'Movie');

      await watchedDatabase.addWatched('user-1', item);
      await watchedDatabase.addWatched('user-2', item);

      final userOneItems = await watchedDatabase.getWatched('user-1');
      final userTwoItems = await watchedDatabase.getWatched('user-2');

      expect(userOneItems, hasLength(1));
      expect(userTwoItems, hasLength(1));
      expect(userOneItems.first.title, 'Movie');
      expect(userTwoItems.first.title, 'Movie');
    });

    test('stores movie and TV show with the same id separately', () async {
      final movie = createItem(id: 10, title: 'Movie', type: 'movie');

      final show = createItem(id: 10, title: 'TV Show', type: 'tv');

      await watchedDatabase.addWatched('user-1', movie);
      await watchedDatabase.addWatched('user-1', show);

      final items = await watchedDatabase.getWatched('user-1');

      expect(items, hasLength(2));
      expect(items.map((item) => item.type).toSet(), {'movie', 'tv'});
    });

    test(
      'updates an existing watched record instead of duplicating it',
      () async {
        final original = createItem(
          id: 20,
          title: 'Original title',
          rating: '7.0',
        );

        final updated = createItem(
          id: 20,
          title: 'Updated title',
          rating: '9.0',
          image: '/updated.jpg',
        );

        await watchedDatabase.addWatched('user-1', original);
        await watchedDatabase.addWatched('user-1', updated);

        final items = await watchedDatabase.getWatched('user-1');

        expect(items, hasLength(1));
        expect(items.first.title, 'Updated title');
        expect(items.first.rating, '9.0');
        expect(items.first.image, '/updated.jpg');
        expect(items.first.genreId, 28);
      },
    );

    test('returns watched items ordered by latest watched time', () async {
      final first = createItem(id: 30, title: 'First');

      final second = createItem(id: 31, title: 'Second');

      await watchedDatabase.addWatched('user-1', first);
      await Future<void>.delayed(const Duration(milliseconds: 20));
      await watchedDatabase.addWatched('user-1', second);

      final items = await watchedDatabase.getWatched('user-1');

      expect(items.map((item) => item.title).toList(), ['Second', 'First']);
    });

    test('removeWatched does not remove another user history', () async {
      final item = createItem(id: 40, title: 'Shared movie');

      await watchedDatabase.addWatched('user-1', item);
      await watchedDatabase.addWatched('user-2', item);

      await watchedDatabase.removeWatched('user-1', item.id, item.type);

      expect(await watchedDatabase.getWatched('user-1'), isEmpty);

      expect(await watchedDatabase.getWatched('user-2'), hasLength(1));
    });
  });
}
