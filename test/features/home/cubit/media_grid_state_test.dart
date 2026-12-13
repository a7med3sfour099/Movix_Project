import 'package:flutter_test/flutter_test.dart';
import 'package:movixapp/core/network/app_exceptions.dart';
import 'package:movixapp/features/home/cubit/media_grid_state.dart';
import 'package:movixapp/features/home/data/media_item.dart';

MediaItem createItem({
  required int id,
  required String title,
  String rating = 'NR',
  String date = '',
}) {
  return MediaItem(
    id: id,
    title: title,
    year: date.length >= 4 ? date.substring(0, 4) : '',
    date: date,
    type: 'movie',
    rating: rating,
  );
}

void main() {
  group('GridSort', () {
    test('contains all expected sorting options', () {
      expect(GridSort.values, [
        GridSort.original,
        GridSort.topRated,
        GridSort.newest,
        GridSort.title,
      ]);
    });
  });

  group('MediaGridLoaded', () {
    final items = [
      createItem(id: 1, title: 'Avatar', rating: '4.0', date: '2022-12-16'),
      createItem(id: 2, title: 'Batman', rating: '4.5', date: '2024-03-01'),
      createItem(id: 3, title: 'Cars', rating: 'NR'),
      createItem(id: 4, title: 'Avengers', rating: '3.5', date: '2019-04-26'),
    ];

    test('visible returns original items by default', () {
      final state = MediaGridLoaded(items: items, hasMore: true);

      expect(state.visible.map((e) => e.id).toList(), [1, 2, 3, 4]);
    });

    test('filters items by query ignoring case', () {
      final state = MediaGridLoaded(items: items, hasMore: true, query: 'av');

      expect(state.visible.map((e) => e.title).toList(), [
        'Avatar',
        'Avengers',
      ]);
    });

    test('sorts items by rating with NR at the end', () {
      final state = MediaGridLoaded(
        items: items,
        hasMore: true,
        sort: GridSort.topRated,
      );

      expect(state.visible.map((e) => e.id).toList(), [2, 1, 4, 3]);
    });

    test('sorts items by newest date and puts missing dates last', () {
      final state = MediaGridLoaded(
        items: items,
        hasMore: true,
        sort: GridSort.newest,
      );

      expect(state.visible.map((e) => e.id).toList(), [2, 1, 4, 3]);
    });

    test('sorts items alphabetically by title', () {
      final state = MediaGridLoaded(
        items: items,
        hasMore: true,
        sort: GridSort.title,
      );

      expect(state.visible.map((e) => e.title).toList(), [
        'Avatar',
        'Avengers',
        'Batman',
        'Cars',
      ]);
    });

    test('copyWith updates state values', () {
      final state = MediaGridLoaded(items: items, hasMore: true, query: 'bat');

      final updated = state.copyWith(
        hasMore: false,
        loadingMore: true,
        sort: GridSort.title,
        searching: true,
      );

      expect(updated.items, items);
      expect(updated.hasMore, false);
      expect(updated.loadingMore, true);
      expect(updated.query, 'bat');
      expect(updated.sort, GridSort.title);
      expect(updated.searching, true);
    });

    test('copyWith clears load more error when requested', () {
      const state = MediaGridLoaded(
        items: [],
        hasMore: true,
        loadMoreError: NetworkException(),
      );

      final updated = state.copyWith(clearLoadMoreError: true);

      expect(updated.loadMoreError, isNull);
    });
  });
}
