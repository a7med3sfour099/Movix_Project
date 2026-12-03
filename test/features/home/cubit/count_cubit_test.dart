import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:movixapp/core/constants/api_endpoints.dart';
import 'package:movixapp/core/network/app_exceptions.dart';
import 'package:movixapp/core/network/result.dart';
import 'package:movixapp/features/home/cubit/count_cubit.dart';
import 'package:movixapp/features/home/cubit/count_state.dart';

void main() {
  group('CountsCubit', () {
    test('initial state should be CountsInitial', () async {
      final cubit = CountsCubit(
        fetchCount: (_, {query}) async => const Success(0),
      );

      expect(cubit.state, isA<CountsInitial>());

      await cubit.close();
    });

    test('should emit Loading then Loaded with correct counts', () async {
      final requestedPaths = <String>[];
      final requestedQueries = <Map<String, dynamic>?>[];

      final cubit = CountsCubit(
        fetchCount: (path, {query}) async {
          requestedPaths.add(path);
          requestedQueries.add(query);

          if (path == ApiEndpoints.discoverMovies) {
            return const Success(100);
          }

          if (path == ApiEndpoints.discoverTvShows) {
            return const Success(200);
          }

          return const Success(300);
        },
      );

      final expectation = expectLater(
        cubit.stream,
        emitsInOrder([
          isA<CountsLoading>(),
          isA<CountsLoaded>()
              .having((state) => state.movies, 'movies', 100)
              .having((state) => state.tvShows, 'tvShows', 200)
              .having((state) => state.actors, 'actors', 300)
              .having((state) => state.total, 'total', 600),
        ]),
      );

      await cubit.loadCounts();
      await expectation;

      expect(requestedPaths, [
        ApiEndpoints.discoverMovies,
        ApiEndpoints.discoverTvShows,
        ApiEndpoints.popularActors,
      ]);

      expect(requestedQueries[0], {'vote_count.gte': 300});
      expect(requestedQueries[1], {'vote_count.gte': 100});
      expect(requestedQueries[2], isNull);

      await cubit.close();
    });

    test('should emit CountsFailure when a request fails', () async {
      final cubit = CountsCubit(
        fetchCount: (path, {query}) async {
          if (path == ApiEndpoints.discoverTvShows) {
            return const Failure(
              NetworkException(userMessage: 'Network error'),
            );
          }

          return const Success(100);
        },
      );

      final expectation = expectLater(
        cubit.stream,
        emitsInOrder([
          isA<CountsLoading>(),
          isA<CountsFailure>().having(
            (state) => state.message,
            'message',
            'Network error',
          ),
        ]),
      );

      await cubit.loadCounts();
      await expectation;
      await cubit.close();
    });

    test('should not emit after cubit is closed', () async {
      final completer = Completer<Result<int>>();

      final cubit = CountsCubit(fetchCount: (_, {query}) => completer.future);

      final loadingFuture = cubit.loadCounts();

      expect(cubit.state, isA<CountsLoading>());

      await cubit.close();

      completer.complete(const Success(100));
      await loadingFuture;

      expect(cubit.state, isA<CountsLoading>());
    });
  });
}
