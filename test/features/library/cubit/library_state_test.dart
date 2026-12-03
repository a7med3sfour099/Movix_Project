import 'package:flutter_test/flutter_test.dart';
import 'package:movixapp/features/home/data/media_item.dart';
import 'package:movixapp/features/library/cubit/library_state.dart';

void main() {
  final item = MediaItem(
    id: 1,
    title: 'Test',
    year: '2026',
    date: '2026-01-01',
    type: 'movie',
    rating: '8.0',
  );

  group('LibraryState', () {
    test('uses empty collections and first tab by default', () {
      const state = LibraryState();

      expect(state.favorites, isEmpty);
      expect(state.watchlist, isEmpty);
      expect(state.history, isEmpty);
      expect(state.selectedTab, 0);
    });

    test('copyWith updates only supplied values', () {
      const state = LibraryState(selectedTab: 1);
      final updated = state.copyWith(favorites: [item], history: [item]);

      expect(updated.favorites, [item]);
      expect(updated.watchlist, isEmpty);
      expect(updated.history, [item]);
      expect(updated.selectedTab, 1);
    });

    test('copyWith preserves existing values', () {
      final state = LibraryState(
        favorites: [item],
        watchlist: [item],
        history: [item],
        selectedTab: 2,
      );

      final updated = state.copyWith();

      expect(updated.favorites, state.favorites);
      expect(updated.watchlist, state.watchlist);
      expect(updated.history, state.history);
      expect(updated.selectedTab, 2);
    });
  });
}
