import 'package:movixapp/core/network/app_exceptions.dart';
import 'package:movixapp/core/network/result.dart';
import 'package:movixapp/features/home/data/media_item.dart';
import 'package:movixapp/features/recommendations/data/recommendation_api.dart';

class RecommendationRepository {
  RecommendationRepository({RecommendationApiDataSource? api})
    : _api = api ?? RecommendationApi();

  final RecommendationApiDataSource _api;

  static const int _maxSeeds = 5;

  Future<Result<List<MediaItem>>> getPersonalizedRecommendations({
    required List<MediaItem> favorites,
    required List<MediaItem> watchlist,
    required List<MediaItem> history,
  }) async {
    final seeds = <String, MediaItem>{};

    for (final item in [...favorites, ...watchlist, ...history]) {
      seeds.putIfAbsent(_mediaKey(item), () => item);
    }

    final selectedSeeds = seeds.values.take(_maxSeeds).toList();

    if (selectedSeeds.isEmpty) {
      return const Success([]);
    }

    // Exclude every item already present in the Library.
    final excludedIds = <String>{
      ...favorites.map(_mediaKey),
      ...watchlist.map(_mediaKey),
      ...history.map(_mediaKey),
    };

    final requests = <Future<Result<List<MediaItem>>>>[];

    for (final item in selectedSeeds) {
      switch (item.type) {
        case 'movie':
          requests.add(_api.getMovieRecommendations(item.id));
        case 'tv':
          requests.add(_api.getTvRecommendations(item.id));
      }
    }

    if (requests.isEmpty) {
      return const Success([]);
    }

    final results = await Future.wait(requests);

    final recommendations = <String, MediaItem>{};
    AppException? firstException;
    var successfulRequests = 0;

    for (final result in results) {
      result.when(
        success: (items) {
          successfulRequests++;

          for (final item in items) {
            final key = _mediaKey(item);

            if (!excludedIds.contains(key)) {
              recommendations.putIfAbsent(key, () => item);
            }
          }
        },
        failure: (exception) {
          firstException ??= exception;
        },
      );
    }

    if (successfulRequests == 0 && firstException != null) {
      return Failure(firstException!);
    }

    return Success(recommendations.values.toList());
  }

  String _mediaKey(MediaItem item) => '${item.type}_${item.id}';
}
