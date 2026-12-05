import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_core_platform_interface/firebase_core_platform_interface.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:movixapp/features/search/data/search_history_database.dart';
import 'package:movixapp/features/search/data/search_result.dart';
import 'package:path/path.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

const movieResult = SearchResult(
  id: 101,
  type: 'movie',
  title: 'Inception',
  image: '/inception.jpg',
  year: 2010,
  date: '2010-07-16',
  rating: 8.8,
  genreIds: [28, 878],
  department: '',
  gender: 0,
);

const actorResult = SearchResult(
  id: 202,
  type: 'person',
  title: 'Leonardo DiCaprio',
  image: '/leo.jpg',
  year: null,
  date: '',
  rating: 9.5,
  genreIds: [],
  department: 'Acting',
  gender: 2,
);

class FakeFirebasePlatform extends FirebasePlatform {
  @override
  FirebaseAppPlatform app([String name = defaultFirebaseAppName]) {
    return FakeFirebaseAppPlatform();
  }

  @override
  Future<FirebaseAppPlatform> initializeApp({
    String? name,
    FirebaseOptions? options,
  }) async {
    return FakeFirebaseAppPlatform();
  }

  @override
  List<FirebaseAppPlatform> get apps => [FakeFirebaseAppPlatform()];
}

class FakeFirebaseAppPlatform extends FirebaseAppPlatform {
  FakeFirebaseAppPlatform()
    : super(
        defaultFirebaseAppName,
        const FirebaseOptions(
          apiKey: 'test',
          appId: 'test',
          messagingSenderId: 'test',
          projectId: 'test',
        ),
      );
}

void main() async {
  TestWidgetsFlutterBinding.ensureInitialized();
  FirebasePlatform.instance = FakeFirebasePlatform();
  await Firebase.initializeApp();

  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMethodCallHandler(
        const MethodChannel('plugins.flutter.io/firebase_auth'),
        (call) async => null,
      );

  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  late SearchHistoryDatabase database;

  setUp(() async {
    final folder = await getDatabasesPath();
    await deleteDatabase(join(folder, 'search_history.db'));
    database = SearchHistoryDatabase();
  });

  group('SearchHistoryDatabase', () {
    test('returns empty lists initially', () async {
      expect(await database.getSearches(), isEmpty);
      expect(await database.getViewed(), isEmpty);
    });

    test('addSearch saves queries and orders newest first', () async {
      await database.addSearch('batman');
      await Future<void>.delayed(const Duration(milliseconds: 5));
      await database.addSearch('interstellar');

      final searches = await database.getSearches();

      expect(searches, ['interstellar', 'batman']);
    });

    test(
      'addSearch moves duplicate query to the front without duplicating',
      () async {
        await database.addSearch('batman');
        await Future<void>.delayed(const Duration(milliseconds: 5));
        await database.addSearch('interstellar');
        await Future<void>.delayed(const Duration(milliseconds: 5));
        await database.addSearch('batman');

        final searches = await database.getSearches();

        expect(searches, ['batman', 'interstellar']);
      },
    );

    test('getSearches limits results to 15 items', () async {
      for (var i = 1; i <= 18; i++) {
        await database.addSearch('query $i');
        await Future<void>.delayed(const Duration(milliseconds: 2));
      }

      final searches = await database.getSearches();

      expect(searches.length, 15);
      expect(searches.first, 'query 18');
      expect(searches.last, 'query 4');
    });

    test('clearSearches deletes all saved search texts', () async {
      await database.addSearch('batman');
      await database.addSearch('joker');

      await database.clearSearches();

      expect(await database.getSearches(), isEmpty);
    });

    test('addViewed saves and maps SearchResult fields newest first', () async {
      await database.addViewed(movieResult);
      await Future<void>.delayed(const Duration(milliseconds: 5));
      await database.addViewed(actorResult);

      final viewed = await database.getViewed();

      expect(viewed.length, 2);
      expect(viewed.first.id, 202);
      expect(viewed.first.type, 'person');
      expect(viewed.first.title, 'Leonardo DiCaprio');
      expect(viewed.first.department, 'Acting');
      expect(viewed.first.gender, 2);

      expect(viewed.last.id, 101);
      expect(viewed.last.year, 2010);
      expect(viewed.last.rating, 8.8);
    });

    test('addViewed replaces existing item with same type and id', () async {
      await database.addViewed(movieResult);
      await Future<void>.delayed(const Duration(milliseconds: 5));
      await database.addViewed(actorResult);
      await Future<void>.delayed(const Duration(milliseconds: 5));
      await database.addViewed(movieResult);

      final viewed = await database.getViewed();

      expect(viewed.map((e) => e.id).toList(), [101, 202]);
    });

    test('getViewed limits results to 10 items', () async {
      for (var i = 1; i <= 12; i++) {
        await database.addViewed(
          SearchResult(
            id: i,
            type: 'movie',
            title: 'Movie $i',
            image: null,
            year: 2020,
            date: '',
            rating: 7.0,
            genreIds: const [],
            department: '',
            gender: 0,
          ),
        );
        await Future<void>.delayed(const Duration(milliseconds: 2));
      }

      final viewed = await database.getViewed();

      expect(viewed.length, 10);
      expect(viewed.first.id, 12);
      expect(viewed.last.id, 3);
    });

    test('clearViewed deletes all viewed history', () async {
      await database.addViewed(movieResult);
      await database.addViewed(actorResult);

      await database.clearViewed();

      expect(await database.getViewed(), isEmpty);
    });

    test('onUpgrade preserves v1 history and migrates it to guest', () async {
      final folder = await getDatabasesPath();
      final dbPath = join(folder, 'search_history.db');

      // Create a database using the original v1 schema.
      final oldDb = await openDatabase(
        dbPath,
        version: 1,
        onCreate: (db, version) async {
          await db.execute('''
        CREATE TABLE searches (
          text TEXT PRIMARY KEY,
          time INTEGER
        )
      ''');

          await db.execute('''
        CREATE TABLE viewed (
          key TEXT PRIMARY KEY,
          id INTEGER,
          type TEXT,
          title TEXT,
          image TEXT,
          year INTEGER,
          rating REAL,
          department TEXT,
          gender INTEGER,
          time INTEGER
        )
      ''');
        },
      );

      // Insert existing v1 data.
      await oldDb.insert('searches', {'text': 'matrix', 'time': 1000});

      await oldDb.insert('viewed', {
        'key': 'movie_101',
        'id': 101,
        'type': 'movie',
        'title': 'The Matrix',
        'image': '/matrix.jpg',
        'year': 1999,
        'rating': 8.7,
        'department': '',
        'gender': 0,
        'time': 2000,
      });

      await oldDb.close();

      // Opening the current database should trigger v1 -> v2 migration.
      final searches = await database.getSearches();
      final viewed = await database.getViewed();

      expect(searches, ['matrix']);

      expect(viewed, hasLength(1));
      expect(viewed.first.id, 101);
      expect(viewed.first.type, 'movie');
      expect(viewed.first.title, 'The Matrix');
      expect(viewed.first.year, 1999);
      expect(viewed.first.rating, 8.7);

      // Verify that the migrated records belong to the guest user.
      final migratedDb = await openDatabase(dbPath, readOnly: true);

      final searchRows = await migratedDb.query('searches');
      final viewedRows = await migratedDb.query('viewed');

      expect(searchRows.first['user_id'], 'guest');
      expect(viewedRows.first['user_id'], 'guest');

      await migratedDb.close();
    });
  });
}
