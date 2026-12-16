import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:movixapp/features/home/data/media_item.dart';
import 'package:movixapp/features/library/cubit/library_cubit.dart';
import 'package:movixapp/features/library/data/watched_database.dart';
import 'package:movixapp/features/profile/data/profile_database.dart';

/// Continue from library_cubit_test.dart

class MockFirebaseAuth extends Mock implements FirebaseAuth {}

class MockUser extends Mock implements User {}

class MockProfileDatabase extends Mock implements ProfileDatabase {}

class MockWatchedDatabase extends Mock implements WatchedDatabase {}

void main() {
  late MockFirebaseAuth auth;
  late MockUser user;
  late MockProfileDatabase profileDb;
  late MockWatchedDatabase watchedDb;
  late StreamController<User?> authChanges;
  late LibraryCubit cubit;

  final movie = MediaItem(
    id: 1,
    title: 'Movie',
    year: '2026',
    date: '2026-01-01',
    type: 'movie',
    rating: '8.0',
  );

  final show = MediaItem(
    id: 2,
    title: 'TV Show',
    year: '2025',
    date: '2025-01-01',
    type: 'tv',
    rating: '9.0',
  );

  setUpAll(() {
    registerFallbackValue(
      MediaItem(
        id: 0,
        title: '',
        year: '',
        date: '',
        type: 'movie',
        rating: '0',
      ),
    );
  });

  setUp(() {
    auth = MockFirebaseAuth();
    user = MockUser();
    profileDb = MockProfileDatabase();
    watchedDb = MockWatchedDatabase();
    authChanges = StreamController<User?>();

    when(() => user.uid).thenReturn('user-1');
    when(() => user.isAnonymous).thenReturn(false);
    when(() => auth.currentUser).thenReturn(user);

    when(() => profileDb.getLibrary(any())).thenAnswer(
      (_) async => (favorites: <MediaItem>[], watchlist: <MediaItem>[]),
    );

    when(
      () => profileDb.saveLibrary(any(), any(), any()),
    ).thenAnswer((_) async {});

    when(
      () => watchedDb.getWatched(any()),
    ).thenAnswer((_) async => <MediaItem>[]);

    when(() => watchedDb.addWatched(any(), any())).thenAnswer((_) async {});

    when(
      () => watchedDb.removeWatched(any(), any(), any()),
    ).thenAnswer((_) async {});

    cubit = LibraryCubit(
      database: profileDb,
      watchedDatabase: watchedDb,
      firebaseAuth: auth,
      authStateChanges: authChanges.stream,
    );
  });

  tearDown(() async {
    await cubit.close();
    await authChanges.close();
  });

  group('LibraryCubit - additional coverage', () {
    test('addToFavorites adds an item only once', () async {
      cubit.addToFavorites(movie);
      cubit.addToFavorites(movie);

      expect(cubit.state.favorites, [movie]);
      expect(cubit.isFavorite(movie.id, movie.type), isTrue);

      await cubit.close();
    });

    test('removeFromFavorites removes only the matching media item', () async {
      cubit.addToFavorites(movie);
      cubit.addToFavorites(show);

      cubit.removeFromFavorites(movie);

      expect(cubit.state.favorites, [show]);
      expect(cubit.isFavorite(movie.id, movie.type), isFalse);
      expect(cubit.isFavorite(show.id, show.type), isTrue);

      await cubit.close();
    });

    test('removeFromWatchlist removes the requested item', () async {
      cubit.toggleWatchlist(movie);
      cubit.toggleWatchlist(show);

      cubit.removeFromWatchlist(movie);

      expect(cubit.state.watchlist, [show]);
      expect(cubit.isInWatchlist(movie.id, movie.type), isFalse);

      await cubit.close();
    });

    test(
      'removeFromHistory removes item and updates watched database',
      () async {
        cubit.markWatched(movie);
        cubit.markWatched(show);

        cubit.removeFromHistory(movie);

        expect(cubit.state.history, [show]);

        await Future<void>.delayed(Duration.zero);

        verify(
          () => watchedDb.removeWatched('user-1', movie.id, movie.type),
        ).called(1);

        await cubit.close();
      },
    );

    test('addFavoriteToWatchlist adds a favorite successfully', () async {
      final result = cubit.addFavoriteToWatchlist(movie);

      expect(result, isTrue);
      expect(cubit.isInWatchlist(movie.id, movie.type), isTrue);

      await cubit.close();
    });

    test('addFavoriteToWatchlist does not duplicate existing item', () async {
      cubit.toggleWatchlist(movie);

      final result = cubit.addFavoriteToWatchlist(movie);

      expect(result, isTrue);
      expect(cubit.state.watchlist, [movie]);

      await cubit.close();
    });

    test('addFavoriteToWatchlist rejects watched items', () async {
      cubit.markWatched(movie);

      final result = cubit.addFavoriteToWatchlist(movie);

      expect(result, isFalse);
      expect(cubit.state.watchlist, isEmpty);

      await cubit.close();
    });

    test('markWatched does not add the same item twice', () async {
      cubit.markWatched(movie);
      cubit.markWatched(movie);

      expect(cubit.state.history, [movie]);

      // Wait for the queued database operation.
      await Future<void>.delayed(const Duration(milliseconds: 10));

      verify(() => watchedDb.addWatched('user-1', movie)).called(1);
    });

    test(
      'toggleFavorite does not modify library for anonymous users',
      () async {
        when(() => user.isAnonymous).thenReturn(true);

        cubit.toggleFavorite(movie);

        expect(cubit.state.favorites, isEmpty);
        verifyNever(() => profileDb.saveLibrary(any(), any(), any()));

        await cubit.close();
      },
    );

    test('toggleWatchlist rejects anonymous users', () async {
      when(() => user.isAnonymous).thenReturn(true);

      final result = cubit.toggleWatchlist(movie);

      expect(result, isFalse);
      expect(cubit.state.watchlist, isEmpty);

      await cubit.close();
    });

    test('markWatched ignores anonymous users', () async {
      when(() => user.isAnonymous).thenReturn(true);

      cubit.markWatched(movie);

      expect(cubit.state.history, isEmpty);
      verifyNever(() => watchedDb.addWatched(any(), any()));

      await cubit.close();
    });

    test('logged out users cannot modify favorites', () async {
      when(() => auth.currentUser).thenReturn(null);

      cubit.toggleFavorite(movie);

      expect(cubit.state.favorites, isEmpty);
      verifyNever(() => profileDb.saveLibrary(any(), any(), any()));

      await cubit.close();
    });

    test('selectTab does not emit when selecting the same tab', () async {
      var emissions = 0;
      final subscription = cubit.stream.listen((_) => emissions++);

      cubit.selectTab(0);

      await Future<void>.delayed(Duration.zero);

      expect(emissions, 0);

      await subscription.cancel();
      await cubit.close();
    });
  });
}
