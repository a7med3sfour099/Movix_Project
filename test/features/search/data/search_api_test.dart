
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:movixapp/core/constants/api_endpoints.dart';
import 'package:movixapp/core/network/api_service.dart';
import 'package:movixapp/core/services/genres_service.dart';
import 'package:movixapp/features/search/data/search_api.dart';
import 'package:movixapp/features/search/data/search_filters.dart';
import 'package:movixapp/features/search/data/search_result.dart';
import 'package:movixapp/core/network/result.dart';

class FakeDioAdapter implements HttpClientAdapter {
  final List<RequestOptions> requests = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);

    final path = options.path;

    if (path.endsWith(ApiEndpoints.movieGenres)) {
      return _response({
        'genres': [
          {'id': 28, 'name': 'Action'},
          {'id': 18, 'name': 'Drama'},
        ],
      });
    }

    if (path.endsWith(ApiEndpoints.tvGenres)) {
      return _response({
        'genres': [
          {'id': 18, 'name': 'Drama'},
          {'id': 10765, 'name': 'Sci-Fi'},
        ],
      });
    }

    return _response({
      'page': 1,
      'total_pages': 1,
      'results': [
        {
          'id': 101,
          'title': 'Test Movie',
          'media_type': 'movie',
          'release_date': '2024-01-01',
          'vote_average': 8.0,
          'genre_ids': [28],
        },
      ],
    });
  }

  ResponseBody _response(Map<String, dynamic> data) {
    return ResponseBody.fromString(
      jsonEncode(data),
      200,
      headers: {
        Headers.contentTypeHeader: ['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  late Dio dio;
  late FakeDioAdapter adapter;
  late ApiService api;
  late GenresService genres;
  late SearchApi searchApi;

  setUp(() {
    adapter = FakeDioAdapter();

    dio = Dio(
      BaseOptions(baseUrl: 'https://example.com/3/'),
    );

    dio.httpClientAdapter = adapter;

    api = ApiService.test(dio: dio);
    genres = GenresService.test(api: api);

    searchApi = SearchApi(
      api: api,
      genresService: genres,
    );
  });

  tearDown(() async {
    await genres.close();
    dio.close(force: true);
  });

  group('SearchApi', () {
    test('search() returns search results', () async {
      final result = await searchApi.search(
        'Test',
        SearchType.movies,
      );

      expect(result, isA<Success<List<SearchResult>>>());

      final results = (result as Success<List<SearchResult>>).data;

      expect(results, hasLength(1));
      expect(results.first.id, 101);
      expect(results.first.type, 'movie');
    });

    test('discover() applies filters and returns results', () async {
      final result = await searchApi.discover(
        const SearchFilters(
          type: SearchType.movies,
          genres: {'Action'},
          minRating: 7,
          decade: 2020,
        ),
      );

      expect(result, isA<Success<List<SearchResult>>>());

      final results = (result as Success<List<SearchResult>>).data;

      expect(results, hasLength(1));
      expect(results.first.id, 101);

      final request = adapter.requests.last;
      expect(request.path, endsWith(ApiEndpoints.discoverMovies));
      expect(request.queryParameters['with_genres'], '28');
      expect(request.queryParameters['vote_average.gte'], 7);
      expect(request.queryParameters['vote_count.gte'], 50);
      expect(request.queryParameters['primary_release_date.gte'], '2020-01-01');
      expect(request.queryParameters['primary_release_date.lte'], '2029-12-31');
    });

    test('genreNames() returns sorted unique genre names', () async {
      final result = await searchApi.genreNames(SearchType.all);

      expect(result, isA<Success<List<String>>>());

      final names = (result as Success<List<String>>).data;

      expect(names, ['Action', 'Drama', 'Sci-Fi']);
    });
  });
}
