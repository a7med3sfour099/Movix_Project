import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:movixapp/features/calendar/data/reminder_item.dart';
import 'package:movixapp/features/home/data/media_item.dart';
import 'package:movixapp/features/profile/data/profile_database.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:path/path.dart' as p;

class MockFirebaseAuth extends Mock implements FirebaseAuth {}

class MockFirebaseUser extends Mock implements User {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  late Directory testDirectory;

  setUpAll(() async {
    testDirectory = await Directory.systemTemp.createTemp(
      'profile_database_test_',
    );

    await databaseFactoryFfi.setDatabasesPath(testDirectory.path);
  });

  tearDownAll(() async {
    await testDirectory.delete(recursive: true);
  });

  group('ProfileDatabase', () {
    test('returns empty image path when user is not authenticated', () async {
      final auth = MockFirebaseAuth();

      when(() => auth.currentUser).thenReturn(null);

      final database = ProfileDatabase(firebaseAuth: auth);

      expect(await database.getImagePath(), '');
      expect(await database.pickImage(), '');
    });

    test(
      'returns empty image path when user has no saved profile image',
      () async {
        final auth = MockFirebaseAuth();
        final user = MockFirebaseUser();

        when(() => auth.currentUser).thenReturn(user);
        when(() => user.uid).thenReturn('image-user');

        final database = ProfileDatabase(firebaseAuth: auth);

        expect(await database.getImagePath(), '');
      },
    );

    test('migrates database from version 1 to version 9', () async {
      final dbPath = p.join(await getDatabasesPath(), 'movix.db');
      await deleteDatabase(dbPath);

      // Simulate the old version 1 database.
      final oldDb = await openDatabase(
        dbPath,
        version: 1,
        onCreate: (db, version) async {
          await db.execute('''
        CREATE TABLE profile (
          id INTEGER PRIMARY KEY,
          image_path TEXT
        )
      ''');

          await db.insert('profile', {
            'id': 1,
            'image_path': 'old_profile.jpg',
          });
        },
      );

      await oldDb.close();

      final database = ProfileDatabase();
      final db = await database.openMyDatabase();

      final profileColumns = await db.rawQuery('PRAGMA table_info(profile)');
      final reminderColumns = await db.rawQuery('PRAGMA table_info(reminders)');

      final profileColumnNames = profileColumns
          .map((column) => column['name'])
          .toSet();

      final reminderColumnNames = reminderColumns
          .map((column) => column['name'])
          .toSet();

      final profile = await db.query('profile');
      final tables = await db.rawQuery(
        "SELECT name FROM sqlite_master WHERE type = 'table'",
      );

      final tableNames = tables.map((row) => row['name']).toSet();

      expect(profileColumnNames, contains('user_id'));
      expect(profile.single['image_path'], 'old_profile.jpg');

      expect(
        reminderColumnNames,
        containsAll(['repeat', 'media_id', 'media_type']),
      );

      expect(
        tableNames,
        containsAll(['library', 'reminders', 'watched', 'ratings']),
      );

      expect(await db.getVersion(), 9);

      await db.close();
    });

    test('converts old ratings when migrating from version 7 to 9', () async {
      final dbPath = p.join(await getDatabasesPath(), 'movix.db');
      await deleteDatabase(dbPath);

      // Simulate a version 7 database.
      final oldDb = await openDatabase(
        dbPath,
        version: 7,
        onCreate: (db, version) async {
          await db.execute('''
        CREATE TABLE profile (
          id INTEGER PRIMARY KEY,
          user_id TEXT,
          image_path TEXT
        )
      ''');

          await db.execute('''
        CREATE TABLE library (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          user_id TEXT NOT NULL,
          media_id INTEGER NOT NULL,
          media_type TEXT NOT NULL,
          title TEXT,
          year TEXT,
          date TEXT,
          rating TEXT,
          genre_id INTEGER,
          image TEXT,
          category TEXT NOT NULL
        )
      ''');

          await db.execute('''
        CREATE TABLE watched (
          user_id TEXT NOT NULL,
          media_id INTEGER NOT NULL,
          media_type TEXT NOT NULL,
          title TEXT,
          year TEXT,
          date TEXT,
          rating TEXT,
          genre_id INTEGER,
          image TEXT,
          watched_at INTEGER
        )
      ''');

          await db.execute('''
        CREATE TABLE reminders (
          id TEXT PRIMARY KEY,
          user_id TEXT NOT NULL,
          category TEXT NOT NULL,
          title TEXT NOT NULL,
          subtitle TEXT NOT NULL,
          time TEXT NOT NULL,
          poster_url TEXT,
          date TEXT NOT NULL,
          repeat TEXT NOT NULL DEFAULT 'none',
          is_enabled INTEGER NOT NULL
        )
      ''');

          await db.insert('library', {
            'user_id': 'user-1',
            'media_id': 10,
            'media_type': 'movie',
            'rating': '8.0',
            'category': 'favorite',
          });

          await db.insert('watched', {
            'user_id': 'user-1',
            'media_id': 20,
            'media_type': 'movie',
            'rating': '6.0',
          });
        },
      );

      await oldDb.close();

      final database = ProfileDatabase();
      final db = await database.openMyDatabase();

      final libraryRows = await db.query('library');
      final watchedRows = await db.query('watched');
      final reminderColumns = await db.rawQuery('PRAGMA table_info(reminders)');

      final reminderColumnNames = reminderColumns
          .map((column) => column['name'])
          .toSet();

      expect(libraryRows.single['rating'], '4.0');
      expect(watchedRows.single['rating'], '3.0');

      expect(reminderColumnNames, containsAll(['media_id', 'media_type']));

      expect(await db.getVersion(), 9);

      await db.close();
    });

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

    test('keeps library data isolated between users', () async {
      final database = ProfileDatabase();

      final userOneItem = MediaItem(
        id: 101,
        title: 'User One Movie',
        year: '2024',
        date: '2024-01-01',
        type: 'movie',
        rating: '4.5',
      );

      final userTwoItem = MediaItem(
        id: 202,
        title: 'User Two Movie',
        year: '2025',
        date: '2025-01-01',
        type: 'movie',
        rating: '3.5',
      );

      await database.saveLibrary('isolation-user-1', [userOneItem], []);
      await database.saveLibrary('isolation-user-2', [userTwoItem], []);

      final userOne = await database.getLibrary('isolation-user-1');
      final userTwo = await database.getLibrary('isolation-user-2');

      expect(userOne.favorites.single.title, 'User One Movie');
      expect(userTwo.favorites.single.title, 'User Two Movie');

      expect(userOne.watchlist, isEmpty);
      expect(userTwo.watchlist, isEmpty);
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

    test('preserves reminder metadata when saving and loading', () async {
      final database = ProfileDatabase();

      final reminder = ReminderItem(
        id: 'metadata-reminder',
        category: 'TV',
        title: 'Test Show',
        subtitle: 'New episode',
        time: '20:30',
        posterUrl: 'poster.jpg',
        date: DateTime(2026, 12, 20),
        repeat: 'weekly',
        isEnabled: false,
        mediaId: 550,
        mediaType: 'tv',
      );

      await database.saveReminders('metadata-user', [reminder]);

      final result = await database.getReminders('metadata-user');

      expect(result, hasLength(1));
      expect(result.first.repeat, 'weekly');
      expect(result.first.isEnabled, isFalse);
      expect(result.first.mediaId, 550);
      expect(result.first.mediaType, 'tv');
      expect(result.first.posterUrl, 'poster.jpg');
    });

    test('clears previous reminders when saving an empty list', () async {
      final database = ProfileDatabase();

      final reminder = ReminderItem(
        id: 'clear-reminder',
        category: 'Movie',
        title: 'Old Reminder',
        subtitle: 'Old',
        time: '12:00',
        posterUrl: '',
        date: DateTime(2026, 12, 20),
        repeat: 'none',
        isEnabled: true,
      );

      await database.saveReminders('clear-user', [reminder]);
      await database.saveReminders('clear-user', []);

      final result = await database.getReminders('clear-user');

      expect(result, isEmpty);
    });
  });
}
