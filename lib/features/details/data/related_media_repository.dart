import 'package:dio/dio.dart';
import 'package:movixapp/core/network/result.dart';
import 'package:movixapp/features/details/data/media_details.dart';
import 'package:movixapp/features/details/data/related_media_api.dart';
import 'package:movixapp/features/details/data/related_media_data.dart';
import 'package:movixapp/features/home/data/media_item.dart';

class RelatedMediaRepository {
  RelatedMediaRepository({RelatedMediaApiDataSource? api})
    : _api = api ?? RelatedMediaApi();

  final RelatedMediaApiDataSource _api;

  Future<Result<RelatedMediaData>> getRelatedMedia({
    required MediaDetails details,
    CancelToken? cancelToken,
  }) async {
    if (details.isTv) {
      return Success(RelatedMediaData(seasons: details.seasons));
    }

    final collectionId = details.collectionId;

    if (collectionId == null) {
      return const Success(RelatedMediaData());
    }

    final result = await _api.getMovieCollection(
      collectionId,
      cancelToken: cancelToken,
    );

    return result.when(
      success: (items) => Success(
        RelatedMediaData(
          movies: _filterAndDeduplicate(items, currentId: details.id),
        ),
      ),
      failure: (exception) => Failure(exception),
    );
  }

  List<MediaItem> _filterAndDeduplicate(
    List<MediaItem> items, {
    required int currentId,
  }) {
    final uniqueItems = <int, MediaItem>{};

    for (final item in items) {
      if (item.id == currentId) continue;

      uniqueItems.putIfAbsent(item.id, () => item);
    }

    return uniqueItems.values.toList();
  }
}
