import 'package:dio/dio.dart';
import 'package:movixapp/core/constants/api_endpoints.dart';
import 'package:movixapp/core/network/api_service.dart';
import 'package:movixapp/core/network/result.dart';
import 'package:movixapp/features/home/data/media_item.dart';

abstract interface class RecommendationApiDataSource {
  Future<Result<List<MediaItem>>> getMovieRecommendations(
    int movieId, {
    CancelToken? cancelToken,
  });

  Future<Result<List<MediaItem>>> getTvRecommendations(
    int tvId, {
    CancelToken? cancelToken,
  });
}

class RecommendationApi implements RecommendationApiDataSource {
  RecommendationApi({ApiService? api}) : _api = api ?? ApiService.instance;

  final ApiService _api;

  @override
  Future<Result<List<MediaItem>>> getMovieRecommendations(
    int movieId, {
    CancelToken? cancelToken,
  }) {
    return _fetchRecommendations(
      ApiEndpoints.movieRecommendations(movieId),
      'movie',
      cancelToken: cancelToken,
    );
  }

  @override
  Future<Result<List<MediaItem>>> getTvRecommendations(
    int tvId, {
    CancelToken? cancelToken,
  }) {
    return _fetchRecommendations(
      ApiEndpoints.tvRecommendations(tvId),
      'tv',
      cancelToken: cancelToken,
    );
  }

  Future<Result<List<MediaItem>>> _fetchRecommendations(
    String path,
    String type, {
    CancelToken? cancelToken,
  }) {
    return _api.get<List<MediaItem>>(
      path,
      query: {'page': 1, 'include_adult': false},
      cancelToken: cancelToken,
      parser: (json) {
        final map = json as Map<String, dynamic>;
        final results = map['results'] as List;

        return [
          for (final raw in results)
            if (raw['poster_path'] != null)
              MediaItem.fromJson(raw as Map<String, dynamic>, type),
        ];
      },
    );
  }
}
