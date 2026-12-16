import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:movixapp/core/network/app_exceptions.dart';
import 'package:movixapp/core/network/result.dart';
import 'package:movixapp/features/details/data/media_details.dart';
import 'package:movixapp/features/details/data/media_season.dart';
import 'package:movixapp/features/details/data/related_media_api.dart';
import 'package:movixapp/features/details/data/related_media_data.dart';
import 'package:movixapp/features/details/data/related_media_repository.dart';
import 'package:movixapp/features/home/data/media_item.dart';

class FakeRelatedMediaApi implements RelatedMediaApiDataSource {
  Result<List<MediaItem>> collectionResult = const Success([]);

  int collectionCalls = 0;

  @override
  Future<Result<List<MediaItem>>> getMovieCollection(
    int collectionId, {
    CancelToken? cancelToken,
  }) async {
    collectionCalls++;
    return collectionResult;
  }
}

MediaItem makeItem({required int id}) {
  return MediaItem(
    id: id,
    title: 'Item $id',
    year: '2024',
    date: '2024-01-01',
    type: 'movie',
    rating: '8.0',
    image: '/poster.jpg',
  );
}

MediaSeason makeSeason({required int id, required int number}) {
  return MediaSeason(
    id: id,
    seasonNumber: number,
    name: 'Season $number',
    overview: '',
    episodeCount: 10,
  );
}

MediaDetails makeDetails({
  int id = 10,
  String type = 'movie',
  int? collectionId = 50,
  List<MediaSeason> seasons = const [],
}) {
  return MediaDetails(
    id: id,
    type: type,
    title: 'Current Media',
    overview: '',
    date: '',
    year: '',
    rating: '8.0',
    rawRating: 8,
    voteCount: 100,
    certification: '',
    language: '',
    genres: const [],
    poster: null,
    backdrop: null,
    trailerKey: null,
    cast: const [],
    status: '',
    collectionId: collectionId,
    seasons: seasons,
  );
}

void main() {
  late FakeRelatedMediaApi fakeApi;
  late RelatedMediaRepository repository;

  setUp(() {
    fakeApi = FakeRelatedMediaApi();
    repository = RelatedMediaRepository(api: fakeApi);
  });

  group('RelatedMediaRepository - Movies', () {
    test('returns empty data when movie has no collection', () async {
      final result = await repository.getRelatedMedia(
        details: makeDetails(collectionId: null),
      );

      expect(result, isA<Success<RelatedMediaData>>());

      final data = (result as Success<RelatedMediaData>).data;

      expect(data.movies, isEmpty);
      expect(data.seasons, isEmpty);
      expect(fakeApi.collectionCalls, 0);
    });

    test('loads collection and removes current movie', () async {
      fakeApi.collectionResult = Success([
        makeItem(id: 10),
        makeItem(id: 11),
        makeItem(id: 12),
      ]);

      final result = await repository.getRelatedMedia(details: makeDetails());

      final data = (result as Success<RelatedMediaData>).data;

      expect(data.movies.map((item) => item.id), [11, 12]);
      expect(data.seasons, isEmpty);
      expect(fakeApi.collectionCalls, 1);
    });

    test('removes duplicate collection items', () async {
      fakeApi.collectionResult = Success([
        makeItem(id: 11),
        makeItem(id: 11),
        makeItem(id: 12),
      ]);

      final result = await repository.getRelatedMedia(details: makeDetails());

      final data = (result as Success<RelatedMediaData>).data;

      expect(data.movies.length, 2);
      expect(data.movies.map((item) => item.id).toSet(), {11, 12});
    });

    test('returns failure when collection request fails', () async {
      fakeApi.collectionResult = Failure(const NetworkException());

      final result = await repository.getRelatedMedia(details: makeDetails());

      expect(result, isA<Failure<RelatedMediaData>>());
    });
  });

  group('RelatedMediaRepository - TV Shows', () {
    test('returns seasons from MediaDetails without API request', () async {
      final seasons = [
        makeSeason(id: 101, number: 1),
        makeSeason(id: 102, number: 2),
        makeSeason(id: 103, number: 3),
      ];

      final result = await repository.getRelatedMedia(
        details: makeDetails(type: 'tv', seasons: seasons),
      );

      final data = (result as Success<RelatedMediaData>).data;

      expect(data.seasons.map((season) => season.seasonNumber), [1, 2, 3]);
      expect(data.movies, isEmpty);
      expect(fakeApi.collectionCalls, 0);
    });

    test('returns empty seasons when TV show has no seasons', () async {
      final result = await repository.getRelatedMedia(
        details: makeDetails(type: 'tv'),
      );

      final data = (result as Success<RelatedMediaData>).data;

      expect(data.seasons, isEmpty);
      expect(data.movies, isEmpty);
      expect(fakeApi.collectionCalls, 0);
    });
  });
}
