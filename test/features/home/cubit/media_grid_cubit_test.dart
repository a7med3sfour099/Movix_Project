import 'package:movixapp/core/data/media_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:movixapp/core/network/app_exceptions.dart';
import 'package:movixapp/core/network/result.dart';
import 'package:movixapp/features/home/cubit/media_grid_cubit.dart';
import 'package:movixapp/features/home/cubit/media_grid_state.dart';
import 'package:movixapp/features/home/data/media_item.dart';

MediaItem createItem({
  required int id,
  String type = 'movie',
  String title = 'Test Movie',
}) {
  return MediaItem(
    id: id,
    title: title,
    year: '2026',
    date: '2026-01-01',
    type: type,
    rating: '8.0',
  );
}

PageResult createPage(List<MediaItem> items, {bool hasMore = false}) {
  return (items: items, hasMore: hasMore);
}

void main() {
  group('MediaGridCubit', () {
    test('loads the first page successfully', () async {
      final item = createItem(id: 1);

      final cubit = MediaGridCubit((page) async => Success(createPage([item])));

      addTearDown(cubit.close);

      await cubit.load();

      expect(cubit.state, isA<MediaGridLoaded>());

      final state = cubit.state as MediaGridLoaded;

      expect(state.items.length, 1);
      expect(state.items.first.id, 1);
      expect(state.hasMore, false);
    });

    test('skips empty pages until it finds items', () async {
      final calls = <int>[];

      final cubit = MediaGridCubit((page) async {
        calls.add(page);

        return Success(switch (page) {
          1 => createPage([], hasMore: true),
          2 => createPage([], hasMore: true),
          3 => createPage([createItem(id: 3)]),
          _ => createPage([]),
        });
      });

      addTearDown(cubit.close);

      await cubit.load();

      final state = cubit.state as MediaGridLoaded;

      expect(calls, [1, 2, 3]);
      expect(state.items.length, 1);
      expect(state.items.first.id, 3);
      expect(state.hasMore, false);
      expect(state.loadingMore, false);
    });

    test('keeps movie and TV items with the same ID', () async {
      final movie = createItem(id: 10, type: 'movie');
      final tv = createItem(id: 10, type: 'tv', title: 'Test TV Show');

      final cubit = MediaGridCubit(
        (page) async => Success(
          page == 1 ? createPage([movie], hasMore: true) : createPage([tv]),
        ),
      );

      addTearDown(cubit.close);

      await cubit.load();
      await cubit.loadMore();

      final state = cubit.state as MediaGridLoaded;

      expect(state.items.length, 2);
      expect(state.items.map((item) => item.type), ['movie', 'tv']);
    });

    test('allows retry after loading more fails', () async {
      var pageTwoAttempts = 0;

      final cubit = MediaGridCubit((page) async {
        if (page == 1) {
          return Success(createPage([createItem(id: 1)], hasMore: true));
        }

        pageTwoAttempts++;

        if (pageTwoAttempts == 1) {
          return const Failure(NetworkException());
        }

        return Success(createPage([createItem(id: 2)]));
      });

      addTearDown(cubit.close);

      await cubit.load();
      await cubit.loadMore();

      var state = cubit.state as MediaGridLoaded;

      expect(state.loadMoreError, isNotNull);
      expect(state.hasMore, true);
      expect(state.loadingMore, false);
      expect(state.items.length, 1);

      await cubit.loadMore();

      state = cubit.state as MediaGridLoaded;

      expect(state.loadMoreError, isNull);
      expect(state.items.length, 2);
      expect(state.hasMore, false);
      expect(state.loadingMore, false);
      expect(pageTwoAttempts, 2);
    });
  });
}
