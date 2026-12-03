import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:movixapp/features/home/data/media_item.dart';
import 'package:movixapp/features/library/cubit/library_cubit.dart';
import 'package:movixapp/features/library/data/watched_database.dart';
import 'package:movixapp/features/profile/data/profile_database.dart';

class MockFirebaseAuth extends Mock implements FirebaseAuth {}

class MockUser extends Mock implements User {}

class MockProfileDatabase extends Mock implements ProfileDatabase {}

class MockWatchedDatabase extends Mock implements WatchedDatabase {}

void main() {
  registerFallbackValue(
    MediaItem(id: 0, title: '', year: '', date: '', type: 'movie', rating: '0'),
  );
  late MockFirebaseAuth firebaseAuth;
  late MockUser user;
  late MockProfileDatabase profileDatabase;
  late MockWatchedDatabase watchedDatabase;
  late StreamController<User?> authChanges;

  final movie = MediaItem(
    id: 1,
    title: 'Movie',
    year: '2026',
    date: '2026-01-01',
    type: 'movie',
    rating: '8.0',
  );

  setUp(() {
    firebaseAuth = MockFirebaseAuth();
    user = MockUser();
    profileDatabase = MockProfileDatabase();
    watchedDatabase = MockWatchedDatabase();
    authChanges = StreamController<User?>();

    when(() => user.uid).thenReturn('user-1');
    when(() => user.isAnonymous).thenReturn(false);
    when(() => firebaseAuth.currentUser).thenReturn(user);
    when(() => profileDatabase.getLibrary(any())).thenAnswer(
      (_) async => (favorites: <MediaItem>[], watchlist: <MediaItem>[]),
    );
    when(
      () => profileDatabase.saveLibrary(any(), any(), any()),
    ).thenAnswer((_) async {});
    when(
      () => watchedDatabase.getWatched(any()),
    ).thenAnswer((_) async => <MediaItem>[]);
    when(
      () => watchedDatabase.addWatched(any(), any()),
    ).thenAnswer((_) async {});
    when(
      () => watchedDatabase.removeWatched(any(), any(), any()),
    ).thenAnswer((_) async {});
  });

  tearDown(() async {
    await authChanges.close();
  });

  group('LibraryCubit', () {
    test('selectTab updates and emits the selected tab', () async {
      final cubit = LibraryCubit(
        database: profileDatabase,
        watchedDatabase: watchedDatabase,
        firebaseAuth: firebaseAuth,
        authStateChanges: authChanges.stream,
      );

      cubit.selectTab(2);

      expect(cubit.state.selectedTab, 2);
      await cubit.close();
    });

    test('toggleFavorite adds and removes a favorite', () async {
      final cubit = LibraryCubit(
        database: profileDatabase,
        watchedDatabase: watchedDatabase,
        firebaseAuth: firebaseAuth,
        authStateChanges: authChanges.stream,
      );

      cubit.toggleFavorite(movie);
      expect(cubit.isFavorite(1, 'movie'), isTrue);

      cubit.toggleFavorite(movie);
      expect(cubit.isFavorite(1, 'movie'), isFalse);
      await cubit.close();
    });

    test('markWatched adds history and removes watchlist', () async {
      final cubit = LibraryCubit(
        database: profileDatabase,
        watchedDatabase: watchedDatabase,
        firebaseAuth: firebaseAuth,
        authStateChanges: authChanges.stream,
      );
      cubit.toggleWatchlist(movie);
      cubit.markWatched(movie);

      expect(cubit.isWatched(1, 'movie'), isTrue);
      expect(cubit.isInWatchlist(1, 'movie'), isFalse);
      await cubit.close();
    });

    test('watched items cannot be added to watchlist', () async {
      final cubit = LibraryCubit(
        database: profileDatabase,
        watchedDatabase: watchedDatabase,
        firebaseAuth: firebaseAuth,
        authStateChanges: authChanges.stream,
      );
      cubit.markWatched(movie);

      expect(cubit.toggleWatchlist(movie), isFalse);
      await cubit.close();
    });

    test('movie and TV with the same id are treated separately', () async {
      final cubit = LibraryCubit(
        database: profileDatabase,
        watchedDatabase: watchedDatabase,
        firebaseAuth: firebaseAuth,
        authStateChanges: authChanges.stream,
      );
      final show = MediaItem(
        id: 1,
        title: 'Show',
        year: '',
        date: '',
        type: 'tv',
        rating: '7',
      );

      cubit.toggleFavorite(movie);
      cubit.toggleFavorite(show);

      expect(cubit.isFavorite(1, 'movie'), isTrue);
      expect(cubit.isFavorite(1, 'tv'), isTrue);
      await cubit.close();
    });
  });
}
