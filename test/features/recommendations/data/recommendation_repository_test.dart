import 'package:flutter_test/flutter_test.dart';
import 'package:movixapp/core/network/app_exceptions.dart';
import 'package:movixapp/core/network/result.dart';
import 'package:movixapp/features/home/data/media_item.dart';
import 'package:movixapp/features/recommendations/data/recommendation_api.dart';
import 'package:movixapp/features/recommendations/data/recommendation_repository.dart';

class FakeRecommendationApi implements RecommendationApiDataSource {
  final Map<int, List<MediaItem>> movieResults = {};
  final Map<int, List<MediaItem>> tvResults = {};

  final List<int> requestedMovies = [];
  final List<int> requestedTv = [];

  bool shouldFail = false;

  @override
  Future<Result<List<MediaItem>>> getMovieRecommendations(
    int movieId, {
    cancelToken,
  }) async {
    requestedMovies.add(movieId);

    if (shouldFail) {
      return const Failure(NetworkException());
    }

    return Success(movieResults[movieId] ?? []);
  }

  @override
  Future<Result<List<MediaItem>>> getTvRecommendations(
    int tvId, {
    cancelToken,
  }) async {
    requestedTv.add(tvId);

    if (shouldFail) {
      return const Failure(NetworkException());
    }

    return Success(tvResults[tvId] ?? []);
  }
}

MediaItem createMedia({required int id, required String type}) {
  return MediaItem(
    id: id,
    title: 'Media $id',
    year: '2024',
    date: '2024-01-01',
    type: type,
    rating: '8.0',
  );
}

void main() {
  late FakeRecommendationApi fakeApi;
  late RecommendationRepository repository;

  setUp(() {
    fakeApi = FakeRecommendationApi();
    repository = RecommendationRepository(api: fakeApi);
  });

  group('RecommendationRepository', () {
    test('returns empty list when there are no source items', () async {
      final result = await repository.getPersonalizedRecommendations(
        favorites: [],
        watchlist: [],
        history: [],
      );

      expect(result, isA<Success<List<MediaItem>>>());
      expect(result.dataOrNull, isEmpty);
      expect(fakeApi.requestedMovies, isEmpty);
      expect(fakeApi.requestedTv, isEmpty);
    });

    test('fetches recommendations for movies and TV shows', () async {
      final movie = createMedia(id: 1, type: 'movie');
      final tv = createMedia(id: 2, type: 'tv');

      fakeApi.movieResults[1] = [createMedia(id: 10, type: 'movie')];

      fakeApi.tvResults[2] = [createMedia(id: 20, type: 'tv')];

      final result = await repository.getPersonalizedRecommendations(
        favorites: [movie],
        watchlist: [tv],
        history: [],
      );

      expect(result, isA<Success<List<MediaItem>>>());

      final recommendations = result.dataOrNull!;

      expect(recommendations, hasLength(2));
      expect(fakeApi.requestedMovies, [1]);
      expect(fakeApi.requestedTv, [2]);
    });

    test('removes duplicate recommendations', () async {
      final movie1 = createMedia(id: 1, type: 'movie');
      final movie2 = createMedia(id: 2, type: 'movie');

      final sharedRecommendation = createMedia(id: 100, type: 'movie');

      fakeApi.movieResults[1] = [sharedRecommendation];
      fakeApi.movieResults[2] = [
        sharedRecommendation,
        createMedia(id: 200, type: 'movie'),
      ];

      final result = await repository.getPersonalizedRecommendations(
        favorites: [movie1, movie2],
        watchlist: [],
        history: [],
      );

      final recommendations = result.dataOrNull!;

      expect(recommendations, hasLength(2));
      expect(recommendations.map((item) => item.id).toSet(), {100, 200});
    });

    test('excludes watched items and source items', () async {
      final source = createMedia(id: 1, type: 'movie');
      final watched = createMedia(id: 10, type: 'movie');

      fakeApi.movieResults[1] = [
        source,
        watched,
        createMedia(id: 20, type: 'movie'),
      ];

      final result = await repository.getPersonalizedRecommendations(
        favorites: [source],
        watchlist: [],
        history: [watched],
      );

      final recommendations = result.dataOrNull!;

      expect(recommendations, hasLength(1));
      expect(recommendations.first.id, 20);
    });

    test('returns failure when all requests fail', () async {
      fakeApi.shouldFail = true;

      final result = await repository.getPersonalizedRecommendations(
        favorites: [createMedia(id: 1, type: 'movie')],
        watchlist: [],
        history: [],
      );

      expect(result, isA<Failure<List<MediaItem>>>());
    });
  });
}
