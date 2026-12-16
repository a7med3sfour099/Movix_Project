import 'package:flutter_test/flutter_test.dart';
import 'package:movixapp/core/network/app_exceptions.dart';
import 'package:movixapp/core/network/result.dart';
import 'package:movixapp/features/details/data/details_api.dart';
import 'package:movixapp/features/details/data/season_details.dart';
import 'package:movixapp/features/details/data/season_details_repository.dart';

class FakeDetailsApi extends DetailsApi {
  FakeDetailsApi();

  int? receivedTvId;
  int? receivedSeasonNumber;

  Result<SeasonDetails> seasonResult = const Success(
    SeasonDetails(id: 1, seasonNumber: 1, name: 'Season', overview: ''),
  );

  @override
  Future<Result<SeasonDetails>> getSeasonDetails(
    int tvId,
    int seasonNumber,
  ) async {
    receivedTvId = tvId;
    receivedSeasonNumber = seasonNumber;
    return seasonResult;
  }
}

void main() {
  late FakeDetailsApi api;
  late SeasonDetailsRepository repository;

  setUp(() {
    api = FakeDetailsApi();
    repository = SeasonDetailsRepository(api: api);
  });

  test('passes TV and season IDs to API', () async {
    await repository.getSeasonDetails(tvId: 100, seasonNumber: 3);

    expect(api.receivedTvId, 100);
    expect(api.receivedSeasonNumber, 3);
  });

  test('returns successful season result from API', () async {
    const season = SeasonDetails(
      id: 30,
      seasonNumber: 3,
      name: 'Test Season',
      overview: 'Overview',
    );

    api.seasonResult = const Success(season);

    final result = await repository.getSeasonDetails(
      tvId: 100,
      seasonNumber: 3,
    );

    expect(result, isA<Success<SeasonDetails>>());
    expect(result.dataOrNull, season);
  });

  test('forwards API failure', () async {
    const exception = NetworkException();
    api.seasonResult = const Failure(exception);

    final result = await repository.getSeasonDetails(
      tvId: 100,
      seasonNumber: 3,
    );

    expect(result, isA<Failure<SeasonDetails>>());
    expect(result.exceptionOrNull, exception);
  });
}
