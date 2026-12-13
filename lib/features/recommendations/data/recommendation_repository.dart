import 'package:dio/dio.dart';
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
    CancelToken? cancelToken,
  }) async {
    final selectedSeeds = _selectSeeds(
      favorites: favorites,
      watchlist: watchlist,
      history: history,
    );

    if (selectedSeeds.isEmpty) {
      return const Success([]);
    }

    final excludedIds = <String>{
      ...favorites.map(_mediaKey),
      ...watchlist.map(_mediaKey),
      ...history.map(_mediaKey),
    };

    final requests = <Future<Result<List<MediaItem>>>>[];

    for (final item in selectedSeeds) {
      switch (item.type) {
        case 'movie':
          requests.add(
            _api.getMovieRecommendations(item.id, cancelToken: cancelToken),
          );
        case 'tv':
          requests.add(
            _api.getTvRecommendations(item.id, cancelToken: cancelToken),
          );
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

  List<MediaItem> _selectSeeds({
    required List<MediaItem> favorites,
    required List<MediaItem> watchlist,
    required List<MediaItem> history,
  }) {
    final sources = [favorites, watchlist, history];
    final selected = <MediaItem>[];
    final selectedIds = <String>{};

    final maxLength = sources.fold<int>(
      0,
      (current, source) => source.length > current ? source.length : current,
    );

    for (
      var index = 0;
      index < maxLength && selected.length < _maxSeeds;
      index++
    ) {
      for (final source in sources) {
        if (index >= source.length) continue;

        final item = source[index];
        final key = _mediaKey(item);

        if (selectedIds.add(key)) {
          selected.add(item);
        }

        if (selected.length == _maxSeeds) break;
      }
    }

    return selected;
  }

  String _mediaKey(MediaItem item) => '${item.type}_${item.id}';
}
