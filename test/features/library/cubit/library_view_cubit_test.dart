import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:movixapp/features/library/cubit/library_cubit.dart';
import 'package:movixapp/features/library/cubit/library_view_cubit.dart';
import 'package:movixapp/features/library/data/library_filter.dart';

void main() {
  late StreamController<User?> authChanges;
  late LibraryCubit library;

  setUp(() {
    authChanges = StreamController<User?>();
    library = LibraryCubit(authStateChanges: authChanges.stream);
  });

  tearDown(() async {
    await library.close();
    await authChanges.close();
  });

  group('LibraryViewCubit', () {
    test('starts with the initial tab and filter', () {
      final cubit = LibraryViewCubit(
        library: library,
        initialTab: LibraryTab.watchlist,
        initialFilter: MediaFilter.movies,
      );

      expect(cubit.state.selectedTab, LibraryTab.watchlist);
      expect(cubit.state.filters[LibraryTab.watchlist], MediaFilter.movies);
      cubit.close();
    });

    test('setFilter updates only the requested tab', () {
      final cubit = LibraryViewCubit(library: library);

      cubit.setFilter(LibraryTab.favorites, MediaFilter.tv);

      expect(cubit.state.filters[LibraryTab.favorites], MediaFilter.tv);
      expect(cubit.state.filters[LibraryTab.watchlist], MediaFilter.all);
      cubit.close();
    });

    test('pageChanged updates the selected tab', () {
      final cubit = LibraryViewCubit(library: library);

      cubit.pageChanged(2);

      expect(cubit.state.selectedTab, LibraryTab.history);
      expect(library.state.selectedTab, 2);
      cubit.close();
    });
  });
}
