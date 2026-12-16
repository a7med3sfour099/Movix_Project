import 'package:flutter_test/flutter_test.dart';
import 'package:movixapp/core/network/app_exceptions.dart';
import 'package:movixapp/core/network/result.dart';
import 'package:movixapp/features/details/cubit/episode_details_cubit.dart';
import 'package:movixapp/features/details/cubit/episode_details_state.dart';
import 'package:movixapp/features/details/data/episode_details.dart';
import 'package:movixapp/features/details/data/episode_details_repository.dart';

class FakeEpisodeDetailsRepository extends EpisodeDetailsRepository {
  Result<EpisodeDetails> result = const Success(_episode);

  int calls = 0;
  int? requestedTvId;
  int? requestedSeason;
  int? requestedEpisode;

  @override
  Future<Result<EpisodeDetails>> getEpisodeDetails({
    required int tvId,
    required int seasonNumber,
    required int episodeNumber,
  }) async {
    calls++;
    requestedTvId = tvId;
    requestedSeason = seasonNumber;
    requestedEpisode = episodeNumber;
    return result;
  }
}

const _episode = EpisodeDetails(
  id: 100,
  name: 'Pilot',
  overview: 'Episode overview',
  runtime: 45,
  rating: 8.5,
);

void main() {
  group('EpisodeDetailsCubit', () {
    late FakeEpisodeDetailsRepository repository;
    late EpisodeDetailsCubit cubit;

    setUp(() {
      repository = FakeEpisodeDetailsRepository();
      cubit = EpisodeDetailsCubit(
        tvId: 10,
        seasonNumber: 2,
        episodeNumber: 3,
        repository: repository,
      );
    });

    tearDown(() async {
      await cubit.close();
    });

    test('starts with initial state', () {
      expect(cubit.state.loading, isFalse);
      expect(cubit.state.hasLoaded, isFalse);
      expect(cubit.state.details, isNull);
      expect(cubit.state.error, isNull);
    });

    test('loads episode details successfully', () async {
      final states = expectLater(
        cubit.stream,
        emitsInOrder([
          isA<EpisodeDetailsState>().having(
            (state) => state.loading,
            'loading',
            true,
          ),
          isA<EpisodeDetailsState>()
              .having((state) => state.loading, 'loading', false)
              .having((state) => state.hasLoaded, 'hasLoaded', true)
              .having((state) => state.details, 'details', _episode),
        ]),
      );

      await cubit.load();
      await states;

      expect(repository.calls, 1);
      expect(repository.requestedTvId, 10);
      expect(repository.requestedSeason, 2);
      expect(repository.requestedEpisode, 3);
    });

    test('emits error when repository fails', () async {
      repository.result = Failure(const NetworkException());

      await cubit.load();

      expect(cubit.state.loading, isFalse);
      expect(cubit.state.hasLoaded, isTrue);
      expect(cubit.state.error, isA<NetworkException>());
      expect(cubit.state.details, isNull);
    });

    test('retry loads episode details again', () async {
      repository.result = Failure(const NetworkException());

      await cubit.load();
      expect(cubit.state.error, isNotNull);

      repository.result = const Success(_episode);

      await cubit.retry();

      expect(repository.calls, 2);
      expect(cubit.state.error, isNull);
      expect(cubit.state.details, _episode);
      expect(cubit.state.hasLoaded, isTrue);
    });

    test('clears previous error before loading again', () async {
      repository.result = Failure(const NetworkException());
      await cubit.load();

      repository.result = const Success(_episode);
      await cubit.load();

      expect(cubit.state.error, isNull);
      expect(cubit.state.details, _episode);
    });
  });
}
