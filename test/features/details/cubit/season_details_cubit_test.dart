import 'package:flutter_test/flutter_test.dart';
import 'package:movixapp/core/network/app_exceptions.dart';
import 'package:movixapp/core/network/result.dart';
import 'package:movixapp/features/details/cubit/season_details_cubit.dart';
import 'package:movixapp/features/details/cubit/season_details_state.dart';
import 'package:movixapp/features/details/data/season_details.dart';
import 'package:movixapp/features/details/data/season_details_repository.dart';

class FakeSeasonDetailsRepository extends SeasonDetailsRepository {
  Result<SeasonDetails> result = const Success(_season);

  int calls = 0;
  int? requestedTvId;
  int? requestedSeason;

  @override
  Future<Result<SeasonDetails>> getSeasonDetails({
    required int tvId,
    required int seasonNumber,
  }) async {
    calls++;
    requestedTvId = tvId;
    requestedSeason = seasonNumber;
    return result;
  }
}

const _season = SeasonDetails(
  id: 20,
  seasonNumber: 2,
  name: 'Season 2',
  overview: 'Season overview',
  episodes: [
    SeasonEpisode(
      id: 100,
      episodeNumber: 1,
      name: 'Episode 1',
      overview: 'First episode',
    ),
  ],
);

void main() {
  group('SeasonDetailsCubit', () {
    late FakeSeasonDetailsRepository repository;
    late SeasonDetailsCubit cubit;

    setUp(() {
      repository = FakeSeasonDetailsRepository();
      cubit = SeasonDetailsCubit(
        tvId: 10,
        seasonNumber: 2,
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
      expect(cubit.state.isEmpty, isFalse);
    });

    test('loads season details successfully', () async {
      final states = expectLater(
        cubit.stream,
        emitsInOrder([
          isA<SeasonDetailsState>().having(
            (state) => state.loading,
            'loading',
            true,
          ),
          isA<SeasonDetailsState>()
              .having((state) => state.loading, 'loading', false)
              .having((state) => state.hasLoaded, 'hasLoaded', true)
              .having((state) => state.details, 'details', _season),
        ]),
      );

      await cubit.load();
      await states;

      expect(repository.calls, 1);
      expect(repository.requestedTvId, 10);
      expect(repository.requestedSeason, 2);
    });

    test('emits error when repository fails', () async {
      repository.result = Failure(const NetworkException());

      await cubit.load();

      expect(cubit.state.loading, isFalse);
      expect(cubit.state.hasLoaded, isTrue);
      expect(cubit.state.error, isA<NetworkException>());
      expect(cubit.state.details, isNull);
      expect(cubit.state.isEmpty, isFalse);
    });

    test('retry loads season details again', () async {
      repository.result = Failure(const NetworkException());

      await cubit.load();
      expect(cubit.state.error, isNotNull);

      repository.result = const Success(_season);
      await cubit.retry();

      expect(repository.calls, 2);
      expect(cubit.state.error, isNull);
      expect(cubit.state.details, _season);
      expect(cubit.state.hasLoaded, isTrue);
      expect(cubit.state.isEmpty, isFalse);
    });

    test('returns empty state when season has no episodes', () async {
      repository.result = const Success(
        SeasonDetails(id: 30, seasonNumber: 3, name: 'Season 3', overview: ''),
      );

      await cubit.load();

      expect(cubit.state.hasLoaded, isTrue);
      expect(cubit.state.isEmpty, isTrue);
    });
  });
}
