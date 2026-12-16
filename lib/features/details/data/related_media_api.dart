import 'package:dio/dio.dart';
import 'package:movixapp/core/constants/api_endpoints.dart';
import 'package:movixapp/core/network/api_service.dart';
import 'package:movixapp/core/network/result.dart';
import 'package:movixapp/features/home/data/media_item.dart';

abstract interface class RelatedMediaApiDataSource {
  Future<Result<List<MediaItem>>> getMovieCollection(
    int collectionId, {
    CancelToken? cancelToken,
  });
}

class RelatedMediaApi implements RelatedMediaApiDataSource {
  RelatedMediaApi({ApiService? api}) : _api = api ?? ApiService.instance;

  final ApiService _api;

  @override
  Future<Result<List<MediaItem>>> getMovieCollection(
    int collectionId, {
    CancelToken? cancelToken,
  }) {
    return _api.get<List<MediaItem>>(
      ApiEndpoints.collectionDetails(collectionId),
      cancelToken: cancelToken,
      parser: (json) {
        final map = json as Map<String, dynamic>;
        final parts = map['parts'] as List? ?? [];

        return [
          for (final raw in parts)
            if (raw is Map<String, dynamic> && raw['poster_path'] != null)
              MediaItem.fromJson(raw, 'movie'),
        ];
      },
    );
  }
}
