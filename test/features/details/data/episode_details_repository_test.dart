import 'package:flutter_test/flutter_test.dart';
import 'package:movixapp/core/network/app_exceptions.dart';
import 'package:movixapp/core/network/result.dart';
import 'package:movixapp/features/details/data/details_api.dart';
import 'package:movixapp/features/details/data/episode_details.dart';
import 'package:movixapp/features/details/data/episode_details_repository.dart';

class FakeDetailsApi extends DetailsApi {
  FakeDetailsApi();

  int? receivedTvId;
  int? receivedSeasonNumber;
  int? receivedEpisodeNumber;

  Result<EpisodeDetails> episodeResult = const Success(
    EpisodeDetails(id: 1, name: 'Episode', overview: ''),
  );

  @override
  Future<Result<EpisodeDetails>> getEpisodeDetails(
    int tvId,
    int seasonNumber,
    int episodeNumber,
  ) async {
    receivedTvId = tvId;
    receivedSeasonNumber = seasonNumber;
    receivedEpisodeNumber = episodeNumber;
    return episodeResult;
  }
}

void main() {
  late FakeDetailsApi api;
  late EpisodeDetailsRepository repository;

  setUp(() {
    api = FakeDetailsApi();
    repository = EpisodeDetailsRepository(api: api);
  });

  test('passes TV, season, and episode IDs to API', () async {
    await repository.getEpisodeDetails(
      tvId: 100,
      seasonNumber: 2,
      episodeNumber: 5,
    );

    expect(api.receivedTvId, 100);
    expect(api.receivedSeasonNumber, 2);
    expect(api.receivedEpisodeNumber, 5);
  });

  test('returns successful episode result from API', () async {
    const episode = EpisodeDetails(
      id: 20,
      name: 'Test Episode',
      overview: 'Overview',
    );

    api.episodeResult = const Success(episode);

    final result = await repository.getEpisodeDetails(
      tvId: 100,
      seasonNumber: 1,
      episodeNumber: 2,
    );

    expect(result, isA<Success<EpisodeDetails>>());
    expect(result.dataOrNull, episode);
  });

  test('forwards API failure', () async {
    const exception = NetworkException();
    api.episodeResult = const Failure(exception);

    final result = await repository.getEpisodeDetails(
      tvId: 100,
      seasonNumber: 1,
      episodeNumber: 2,
    );

    expect(result, isA<Failure<EpisodeDetails>>());
    expect(result.exceptionOrNull, exception);
  });
}
