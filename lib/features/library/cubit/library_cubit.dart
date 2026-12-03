import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:movixapp/features/library/data/watched_database.dart';
import 'package:movixapp/features/home/data/media_item.dart';
import 'package:movixapp/features/profile/data/profile_database.dart';
import 'library_state.dart';
import 'dart:developer' as developer;

class LibraryCubit extends Cubit<LibraryState> {
  LibraryCubit({
    ProfileDatabase? database,
    WatchedDatabase? watchedDatabase,
    FirebaseAuth? firebaseAuth,
    Stream<User?>? authStateChanges,
  }) : _database = database ?? ProfileDatabase(),
       _watchedDatabase = watchedDatabase ?? WatchedDatabase(),
       _firebaseAuth = firebaseAuth,
       super(const LibraryState()) {
    _authSubscription =
        (authStateChanges ?? FirebaseAuth.instance.authStateChanges()).listen((
          user,
        ) async {
          if (isClosed) return;

          final generation = ++loadGeneration;

          emit(LibraryState(selectedTab: state.selectedTab));

          if (user == null || user.isAnonymous) return;

          await _loadLibraryForUser(user.uid, generation);
        });
  }

  final ProfileDatabase _database;
  final WatchedDatabase _watchedDatabase;
  final FirebaseAuth? _firebaseAuth;
  late final StreamSubscription<User?> _authSubscription;
  int loadGeneration = 0;

  FirebaseAuth get _auth => _firebaseAuth ?? FirebaseAuth.instance;

  void selectTab(int index) {
    if (state.selectedTab != index) {
      emit(state.copyWith(selectedTab: index));
    }
  }

  Future<void> _writeQueue = Future<void>.value();

  void _enqueueWrite(String operationName, Future<void> Function() operation) {
    _writeQueue = _writeQueue.then((_) => operation()).catchError((
      Object error,
      StackTrace stackTrace,
    ) {
      developer.log(
        'Library $operationName failed',
        name: 'LibraryCubit',
        error: error,
        stackTrace: stackTrace,
      );
    });
  }

  Future<void> _loadLibraryForUser(String userId, int generation) async {
    try {
      final lib = await _database.getLibrary(userId);

      var watched = <MediaItem>[];
      try {
        watched = await _watchedDatabase.getWatched(userId);
      } catch (error, stackTrace) {
        developer.log(
          'Failed to load watched history',
          name: 'LibraryCubit',
          error: error,
          stackTrace: stackTrace,
        );
      }

      if (isClosed ||
          generation != loadGeneration ||
          _auth.currentUser?.uid != userId) {
        return;
      }

      emit(
        LibraryState(
          favorites: lib.favorites,
          watchlist: lib.watchlist,
          history: watched,
          selectedTab: state.selectedTab,
        ),
      );
    } catch (error, stackTrace) {
      developer.log(
        'Failed to load library',
        name: 'LibraryCubit',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  Future<void> _persist() async {
    final userId = _auth.currentUser?.uid;
    if (userId == null) return;
    final favorites = List<MediaItem>.unmodifiable(state.favorites);
    final watchlist = List<MediaItem>.unmodifiable(state.watchlist);

    _enqueueWrite(
      'save library',
      () => _database.saveLibrary(userId, favorites, watchlist),
    );
  }

  Future<void> _saveWatched(MediaItem item) async {
    final userId = _auth.currentUser?.uid;
    if (userId == null) return;
    _enqueueWrite(
      'save watched item',
      () => _watchedDatabase.addWatched(userId, item),
    );
  }

  Future<void> _deleteWatched(MediaItem item) async {
    final userId = _auth.currentUser?.uid;
    if (userId == null) return;
    _enqueueWrite(
      'delete watched item',
      () => _watchedDatabase.removeWatched(userId, item.id, item.type),
    );
  }

  bool _same(MediaItem item, int id, String type) =>
      item.id == id && item.type == type;
  void toggleFavorite(MediaItem item) {
    if (_auth.currentUser?.isAnonymous ?? true) return;

    final favorites = List<MediaItem>.from(state.favorites);
    final index = favorites.indexWhere(
      (element) => _same(element, item.id, item.type),
    );

    if (index >= 0) {
      favorites.removeAt(index);
    } else {
      favorites.add(item);
    }

    emit(state.copyWith(favorites: favorites));
    _persist();
  }

  void removeFromFavorites(MediaItem item) {
    if (_auth.currentUser?.isAnonymous ?? true) return;

    final favorites = List<MediaItem>.from(state.favorites);
    favorites.removeWhere((element) => _same(element, item.id, item.type));

    emit(state.copyWith(favorites: favorites));
    _persist();
  }

  bool toggleWatchlist(MediaItem item) {
    if (_auth.currentUser?.isAnonymous ?? true) return false;

    if (isWatched(item.id, item.type) && !isInWatchlist(item.id, item.type)) {
      return false;
    }

    final watchlist = List<MediaItem>.from(state.watchlist);
    final index = watchlist.indexWhere(
      (element) => _same(element, item.id, item.type),
    );

    if (index >= 0) {
      watchlist.removeAt(index);
    } else {
      watchlist.add(item);
    }

    emit(state.copyWith(watchlist: watchlist));
    _persist();
    return true;
  }

  void removeFromWatchlist(MediaItem item) {
    if (_auth.currentUser?.isAnonymous ?? true) return;

    final watchlist = List<MediaItem>.from(state.watchlist);
    watchlist.removeWhere((element) => _same(element, item.id, item.type));
    emit(state.copyWith(watchlist: watchlist));
    _persist();
  }

  void markWatched(MediaItem item) {
    if (_auth.currentUser?.isAnonymous ?? true) return;
    if (isWatched(item.id, item.type)) return;

    final history = [item, ...state.history];
    final watchlist = state.watchlist
        .where((element) => !_same(element, item.id, item.type))
        .toList();
    final watchlistChanged = watchlist.length != state.watchlist.length;

    emit(state.copyWith(history: history, watchlist: watchlist));
    _saveWatched(item);
    if (watchlistChanged) _persist();
  }

  void removeFromHistory(MediaItem item) {
    if (_auth.currentUser?.isAnonymous ?? true) return;

    final history = state.history
        .where((element) => !_same(element, item.id, item.type))
        .toList();

    emit(state.copyWith(history: history));
    _deleteWatched(item);
  }

  bool addFavoriteToWatchlist(MediaItem item) {
    if (_auth.currentUser?.isAnonymous ?? true) {
      return false;
    }

    if (isWatched(item.id, item.type)) return false;
    if (isInWatchlist(item.id, item.type)) return true;

    final watchlist = List<MediaItem>.from(state.watchlist)..add(item);

    emit(state.copyWith(watchlist: watchlist));
    _persist();
    return true;
  }

  void addToFavorites(MediaItem item) {
    if (_auth.currentUser?.isAnonymous ?? true) return;

    if (isFavorite(item.id, item.type)) return;

    final favorites = List<MediaItem>.from(state.favorites)..add(item);

    emit(state.copyWith(favorites: favorites));
    _persist();
  }

  bool isWatched(int id, String type) {
    return state.history.any((item) => _same(item, id, type));
  }

  bool isFavorite(int id, String type) {
    return state.favorites.any((item) => _same(item, id, type));
  }

  bool isInWatchlist(int id, String type) {
    return state.watchlist.any((item) => _same(item, id, type));
  }

  @override
  Future<void> close() async {
    _authSubscription.cancel();
    await _writeQueue;
    return super.close();
  }
}
