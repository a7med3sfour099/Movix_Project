import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:movixapp/core/network/app_exceptions.dart';
import 'package:movixapp/core/network/result.dart';
import 'package:movixapp/features/actors/cubit/actors_cubit.dart';
import 'package:movixapp/features/actors/data/actor.dart';
import 'package:movixapp/features/actors/data/actors_repository.dart';

const actor1 = Actor(
  id: 1,
  name: 'Actor One',
  department: 'Acting',
  gender: 1,
  popularity: 20,
  knownFor: [],
);

const actor2 = Actor(
  id: 2,
  name: 'Actor Two',
  department: 'Acting',
  gender: 2,
  popularity: 30,
  knownFor: [],
);

const actor3 = Actor(
  id: 3,
  name: 'Actor Three',
  department: 'Acting',
  gender: 1,
  popularity: 40,
  knownFor: [],
);

const firstPage = (items: [actor1, actor2], hasMore: true, nextPage: 2);

const secondPage = (items: [actor3], hasMore: false, nextPage: 3);

void main() {
  group('ActorsCubit', () {
    test('starts with loading state', () async {
      final cubit = ActorsCubit(
        (_) async => const Success<ActorsPage>(firstPage),
      );

      expect(cubit.state.loading, isTrue);
      expect(cubit.state.items, isEmpty);

      await cubit.close();
    });

    test('loads actors successfully', () async {
      var requestedPage = 0;

      final cubit = ActorsCubit((page) async {
        requestedPage = page;
        return const Success<ActorsPage>(firstPage);
      });

      await cubit.load();

      expect(requestedPage, 1);
      expect(cubit.state.loading, isFalse);
      expect(cubit.state.error, isNull);
      expect(cubit.state.items, [actor1, actor2]);
      expect(cubit.state.hasMore, isTrue);

      await cubit.close();
    });

    test('emits error when loading returns Failure', () async {
      final cubit = ActorsCubit(
        (_) async => const Failure<ActorsPage>(UnknownException()),
      );

      await cubit.load();

      expect(cubit.state.loading, isFalse);
      expect(cubit.state.error, 'Something went wrong, try again');
      expect(cubit.state.items, isEmpty);

      await cubit.close();
    });

    test('emits error when fetch throws', () async {
      final cubit = ActorsCubit((_) async => throw Exception('Network error'));

      await cubit.load();

      expect(cubit.state.error, 'Something went wrong, try again');

      await cubit.close();
    });

    test('loadMore appends the next page', () async {
      final requestedPages = <int>[];

      final cubit = ActorsCubit((page) async {
        requestedPages.add(page);

        return page == 1
            ? const Success<ActorsPage>(firstPage)
            : const Success<ActorsPage>(secondPage);
      });

      await cubit.load();
      await cubit.loadMore();

      expect(requestedPages, [1, 2]);
      expect(cubit.state.items, [actor1, actor2, actor3]);
      expect(cubit.state.hasMore, isFalse);
      expect(cubit.state.loadingMore, isFalse);

      await cubit.close();
    });

    test('loadMore removes duplicate actors', () async {
      final duplicatePage = (
        items: [actor2, actor3],
        hasMore: false,
        nextPage: 3,
      );

      final cubit = ActorsCubit((page) async {
        return page == 1
            ? const Success<ActorsPage>(firstPage)
            : Success<ActorsPage>(duplicatePage);
      });

      await cubit.load();
      await cubit.loadMore();

      expect(cubit.state.items.map((actor) => actor.id).toList(), [1, 2, 3]);

      await cubit.close();
    });

    test('does not load more while initial loading is active', () async {
      final completer = Completer<Result<ActorsPage>>();
      var calls = 0;

      final cubit = ActorsCubit((_) {
        calls++;
        return completer.future;
      });

      final loading = cubit.load();
      await cubit.loadMore();

      expect(calls, 1);

      completer.complete(const Success<ActorsPage>(firstPage));
      await loading;

      await cubit.close();
    });

    test('does not load more when hasMore is false', () async {
      var calls = 0;

      final noMorePage = (items: [actor1], hasMore: false, nextPage: 2);

      final cubit = ActorsCubit((_) async {
        calls++;
        return Success<ActorsPage>(noMorePage);
      });

      await cubit.load();
      await cubit.loadMore();

      expect(calls, 1);
      expect(cubit.state.items, [actor1]);

      await cubit.close();
    });

    test('preserves existing items when loadMore returns Failure', () async {
      final cubit = ActorsCubit((page) async {
        if (page == 1) {
          return const Success<ActorsPage>(firstPage);
        }

        return const Failure<ActorsPage>(UnknownException());
      });

      await cubit.load();
      await cubit.loadMore();

      expect(cubit.state.items, [actor1, actor2]);
      expect(cubit.state.hasMore, isTrue);
      expect(cubit.state.loadingMore, isFalse);
      expect(cubit.state.error, isNull);

      await cubit.close();
    });

    test('preserves existing items when loadMore throws', () async {
      final cubit = ActorsCubit((page) async {
        if (page == 1) {
          return const Success<ActorsPage>(firstPage);
        }

        throw Exception('Network error');
      });

      await cubit.load();
      await cubit.loadMore();

      expect(cubit.state.items, [actor1, actor2]);
      expect(cubit.state.hasMore, isTrue);
      expect(cubit.state.loadingMore, isFalse);

      await cubit.close();
    });

    test('ignores an outdated load response', () async {
      final firstRequest = Completer<Result<ActorsPage>>();
      var calls = 0;

      final cubit = ActorsCubit((_) {
        calls++;
        if (calls == 1) return firstRequest.future;

        return Future.value(const Success<ActorsPage>(secondPage));
      });

      final firstLoad = cubit.load();
      await cubit.load();

      firstRequest.complete(const Success<ActorsPage>(firstPage));
      await firstLoad;

      expect(cubit.state.items, [actor3]);
      expect(calls, 2);

      await cubit.close();
    });

    test('ignores response when cubit is closed', () async {
      final completer = Completer<Result<ActorsPage>>();

      final cubit = ActorsCubit((_) => completer.future);

      final loading = cubit.load();
      await cubit.close();

      completer.complete(const Success<ActorsPage>(firstPage));
      await loading;

      expect(cubit.isClosed, isTrue);
    });
  });
}
