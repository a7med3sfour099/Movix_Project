import 'package:flutter_test/flutter_test.dart';
import 'package:movixapp/core/constants/api_endpoints.dart';

void main() {
  group('ApiEndpoints', () {
    group('Trending endpoints', () {
      test('returns correct trending endpoints', () {
        expect(ApiEndpoints.trendingAllDay, 'trending/all/day');
        expect(ApiEndpoints.trendingAllWeek, 'trending/all/week');

        expect(ApiEndpoints.trendingMoviesDay, 'trending/movie/day');
        expect(ApiEndpoints.trendingMoviesWeek, 'trending/movie/week');

        expect(ApiEndpoints.trendingTvDay, 'trending/tv/day');
        expect(ApiEndpoints.trendingTvWeek, 'trending/tv/week');

        expect(ApiEndpoints.trendingActorsDay, 'trending/person/day');
        expect(ApiEndpoints.trendingActorsWeek, 'trending/person/week');
      });
    });

    group('Movie endpoints', () {
      test('returns correct movie endpoints', () {
        expect(ApiEndpoints.discoverMovies, 'discover/movie');
        expect(ApiEndpoints.popularMovies, 'movie/popular');
        expect(ApiEndpoints.topRatedMovies, 'movie/top_rated');
        expect(ApiEndpoints.nowPlayingMovies, 'movie/now_playing');
        expect(ApiEndpoints.upcomingMovies, 'movie/upcoming');
      });
    });

    group('TV endpoints', () {
      test('returns correct TV endpoints', () {
        expect(ApiEndpoints.discoverTvShows, 'discover/tv');
        expect(ApiEndpoints.popularTvShows, 'tv/popular');
        expect(ApiEndpoints.topRatedTvShows, 'tv/top_rated');
        expect(ApiEndpoints.airingTodayTvShows, 'tv/airing_today');
        expect(ApiEndpoints.onTheAirTvShows, 'tv/on_the_air');
      });

      test('builds TV season details endpoint', () {
        expect(ApiEndpoints.tvSeasonDetails(123, 2), 'tv/123/season/2');
      });
    });

    group('Actor and genre endpoints', () {
      test('returns correct actor endpoint', () {
        expect(ApiEndpoints.popularActors, 'person/popular');
      });

      test('returns correct genre endpoints', () {
        expect(ApiEndpoints.movieGenres, 'genre/movie/list');
        expect(ApiEndpoints.tvGenres, 'genre/tv/list');
      });

      test('builds genre endpoint dynamically', () {
        expect(ApiEndpoints.genreList('movie'), 'genre/movie/list');
        expect(ApiEndpoints.genreList('tv'), 'genre/tv/list');
      });
    });

    group('Search endpoints', () {
      test('returns correct search endpoints', () {
        expect(ApiEndpoints.searchMulti, 'search/multi');
        expect(ApiEndpoints.searchMovies, 'search/movie');
        expect(ApiEndpoints.searchTvShows, 'search/tv');
        expect(ApiEndpoints.searchActors, 'search/person');
      });
    });

    group('Details endpoints', () {
      test('builds movie details endpoint', () {
        expect(ApiEndpoints.movieDetails(550), 'movie/550');
      });

      test('builds TV details endpoint', () {
        expect(ApiEndpoints.tvDetails(1399), 'tv/1399');
      });

      test('builds actor details endpoint', () {
        expect(ApiEndpoints.actorDetails(287), 'person/287');
      });

      test('builds collection details endpoint', () {
        expect(ApiEndpoints.collectionDetails(123), 'collection/123');
      });
    });

    group('Recommendation endpoints', () {
      test('builds movie recommendations endpoint', () {
        expect(
          ApiEndpoints.movieRecommendations(550),
          'movie/550/recommendations',
        );
      });

      test('builds TV recommendations endpoint', () {
        expect(ApiEndpoints.tvRecommendations(1399), 'tv/1399/recommendations');
      });
    });
  });
}
