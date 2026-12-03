import 'package:flutter_test/flutter_test.dart';
import 'package:movixapp/features/library/cubit/library_view_state.dart';
import 'package:movixapp/features/library/data/library_filter.dart';

void main() {
  group('LibraryViewState', () {
    test('copyWith updates selected tab', () {
      const state = LibraryViewState(
        selectedTab: LibraryTab.favorites,
        filters: {
          LibraryTab.favorites: MediaFilter.all,
          LibraryTab.watchlist: MediaFilter.all,
          LibraryTab.history: MediaFilter.all,
        },
      );

      final updated = state.copyWith(selectedTab: LibraryTab.history);

      expect(updated.selectedTab, LibraryTab.history);
      expect(updated.filters, state.filters);
    });

    test('copyWith updates filters', () {
      const state = LibraryViewState(
        selectedTab: LibraryTab.favorites,
        filters: {
          LibraryTab.favorites: MediaFilter.all,
          LibraryTab.watchlist: MediaFilter.all,
          LibraryTab.history: MediaFilter.all,
        },
      );

      final filters = {
        for (final tab in LibraryTab.values) tab: MediaFilter.movies,
      };
      final updated = state.copyWith(filters: filters);

      expect(updated.filters[LibraryTab.favorites], MediaFilter.movies);
      expect(updated.filters[LibraryTab.history], MediaFilter.movies);
    });
  });
}
