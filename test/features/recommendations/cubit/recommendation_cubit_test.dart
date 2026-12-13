import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:movixapp/core/network/app_exceptions.dart';
import 'package:movixapp/core/network/result.dart';
import 'package:movixapp/features/home/data/media_item.dart';
import 'package:movixapp/features/recommendations/cubit/recommendation_cubit.dart';
import 'package:movixapp/features/recommendations/data/recommendation_repository.dart';

class MockRecommendationRepository extends Mock
    implements RecommendationRepository {}

MediaItem createMediaItem({
  int id = 1,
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

void main() {
  late MockRecommendationRepository repository;
  late RecommendationCubit cubit;

  final movie = createMediaItem();

  setUp(() {
    repository = MockRecommendationRepository();
    cubit = RecommendationCubit(repository: repository);
  });

  tearDown(() async {
    await cubit.close();
  });

  group('RecommendationCubit', () {
    test('starts with initial state', () {
      expect(cubit.state.loading, false);
      expect(cubit.state.recommendations, isEmpty);
      expect(cubit.state.error, isNull);
    });

    test(
      'emits loading then success when recommendations load successfully',
      () async {
        when(
          () => repository.getPersonalizedRecommendations(
            favorites: any(named: 'favorites'),
            watchlist: any(named: 'watchlist'),
            history: any(named: 'history'),
            cancelToken: any(named: 'cancelToken'),
          ),
        ).thenAnswer((_) async => Success<List<MediaItem>>([movie]));

        final future = cubit.loadRecommendations(
          favorites: [movie],
          watchlist: [],
          history: [],
        );

        expect(cubit.state.loading, true);

        await future;

        expect(cubit.state.loading, false);
        expect(cubit.state.recommendations, [movie]);
        expect(cubit.state.error, isNull);

        verify(
          () => repository.getPersonalizedRecommendations(
            favorites: [movie],
            watchlist: [],
            history: [],
            cancelToken: any(named: 'cancelToken'),
          ),
        ).called(1);
      },
    );

    test('emits failure when repository returns an error', () async {
      when(
        () => repository.getPersonalizedRecommendations(
          favorites: any(named: 'favorites'),
          watchlist: any(named: 'watchlist'),
          history: any(named: 'history'),
          cancelToken: any(named: 'cancelToken'),
        ),
      ).thenAnswer((_) async => Failure<List<MediaItem>>(NetworkException()));

      await cubit.loadRecommendations(
        favorites: [movie],
        watchlist: [],
        history: [],
      );

      expect(cubit.state.loading, false);
      expect(cubit.state.recommendations, isEmpty);
      expect(cubit.state.error, isA<NetworkException>());
    });

    test(
      'uses generic error message when an unexpected exception occurs',
      () async {
        when(
          () => repository.getPersonalizedRecommendations(
            favorites: any(named: 'favorites'),
            watchlist: any(named: 'watchlist'),
            history: any(named: 'history'),
            cancelToken: any(named: 'cancelToken'),
          ),
        ).thenAnswer((_) async {
          throw Exception('Unexpected error');
        });

        await cubit.loadRecommendations(
          favorites: [movie],
          watchlist: [],
          history: [],
        );

        expect(cubit.state.loading, false);

        final error = cubit.state.error;

        expect(error, isA<UnknownException>());
        expect((error as UnknownException).cause, isA<Exception>());
      },
    );

    test(
      'retries recommendations using previously saved library data',
      () async {
        var callCount = 0;

        when(
          () => repository.getPersonalizedRecommendations(
            favorites: any(named: 'favorites'),
            watchlist: any(named: 'watchlist'),
            history: any(named: 'history'),
            cancelToken: any(named: 'cancelToken'),
          ),
        ).thenAnswer((_) async {
          callCount++;

          if (callCount == 1) {
            return Failure<List<MediaItem>>(NetworkException());
          }

          return Success<List<MediaItem>>([movie]);
        });

        await cubit.loadRecommendations(
          favorites: [movie],
          watchlist: [],
          history: [],
        );

        expect(cubit.state.error, isNotNull);

        await cubit.retry();

        expect(callCount, 2);
        expect(cubit.state.loading, false);
        expect(cubit.state.recommendations, [movie]);
        expect(cubit.state.error, isNull);

        verify(
          () => repository.getPersonalizedRecommendations(
            favorites: [movie],
            watchlist: [],
            history: [],
            cancelToken: any(named: 'cancelToken'),
          ),
        ).called(2);
      },
    );

    test('clears recommendations and resets state', () async {
      when(
        () => repository.getPersonalizedRecommendations(
          favorites: any(named: 'favorites'),
          watchlist: any(named: 'watchlist'),
          history: any(named: 'history'),
          cancelToken: any(named: 'cancelToken'),
        ),
      ).thenAnswer((_) async => Success<List<MediaItem>>([movie]));

      await cubit.loadRecommendations(
        favorites: [movie],
        watchlist: [],
        history: [],
      );

      expect(cubit.state.recommendations, [movie]);

      cubit.clear();

      expect(cubit.state.loading, false);
      expect(cubit.state.recommendations, isEmpty);
      expect(cubit.state.error, isNull);
    });
  });
}
