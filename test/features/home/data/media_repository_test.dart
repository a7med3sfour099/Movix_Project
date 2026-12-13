import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:movixapp/core/data/media_repository.dart';
import 'package:movixapp/core/network/api_service.dart';
import 'package:movixapp/core/network/result.dart';
import 'package:movixapp/features/home/data/media_item.dart';
import 'package:movixapp/features/home/data/movie_details.dart';

class FakeAdapter implements HttpClientAdapter {
  FakeAdapter(this.handler);

  final ResponseBody Function(RequestOptions options) handler;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    return handler(options);
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  late Dio dio;
  late MediaRepository repository;
  late List<RequestOptions> requests;

  ResponseBody response(Map<String, dynamic> data) {
    return ResponseBody.fromString(
      jsonEncode(data),
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  Map<String, dynamic> media({
    required int id,
    String type = 'movie',
    String date = '2030-01-01',
  }) {
    return {
      'id': id,
      'media_type': type,
      'title': 'Movie $id',
      'release_date': date,
      'poster_path': '/poster.jpg',
      'vote_average': 8.0,
      'genre_ids': [28],
    };
  }

  Map<String, dynamic> movieDetails({
    int id = 10,
    String title = 'Test Movie',
  }) {
    return {
      'id': id,
      'title': title,
      'overview': 'Test overview',
      'release_date': '2026-05-20',
      'runtime': 150,
      'vote_average': 8.5,
      'genres': [
        {'id': 28, 'name': 'Action'},
      ],
      'poster_path': '/poster.jpg',
      'videos': {
        'results': [
          {'type': 'Trailer', 'key': 'trailer_key'},
        ],
      },
    };
  }

  setUp(() {
    requests = [];

    dio = Dio(BaseOptions(baseUrl: 'https://api.test.com/3/'));

    dio.httpClientAdapter = FakeAdapter((options) {
      requests.add(options);
      return response({'results': [], 'total_pages': 1});
    });

    repository = MediaRepository.test(api: ApiService.test(dio: dio));
  });

  tearDown(() {
    dio.close(force: true);
  });

  group('getList', () {
    test('fetches first page and excludes adult content', () async {
      dio.httpClientAdapter = FakeAdapter((options) {
        requests.add(options);

        return response({
          'results': [media(id: 1), media(id: 2)],
        });
      });

      final result = await repository.getList('/discover/movie', 'movie');

      expect(result, isA<Success<List<MediaItem>>>());

      final items = (result as Success<List<MediaItem>>).data;

      expect(items.length, 2);
      expect(requests.first.queryParameters['page'], 1);
      expect(requests.first.queryParameters['include_adult'], false);
    });

    test('fetches multiple pages and removes duplicates correctly', () async {
      dio.httpClientAdapter = FakeAdapter((options) {
        requests.add(options);

        final page = options.queryParameters['page'];

        if (page == 1) {
          return response({
            'results': [media(id: 1), media(id: 2)],
          });
        }

        return response({
          'results': [media(id: 2), media(id: 1, type: 'tv'), media(id: 3)],
        });
      });

      final result = await repository.getList(
        '/discover/movie',
        'movie',
        pages: 2,
      );

      expect(result, isA<Success<List<MediaItem>>>());

      final items = (result as Success<List<MediaItem>>).data;

      expect(requests.length, 2);
      expect(items.length, 4);

      // Same ID with different types must be preserved.
      expect(items.where((item) => item.id == 1).length, 2);
    });
  });

  group('getPage', () {
    test('returns items and hasMore when more pages exist', () async {
      dio.httpClientAdapter = FakeAdapter((options) {
        requests.add(options);

        return response({
          'results': [media(id: 1)],
          'total_pages': 5,
        });
      });

      final result = await repository.getPage(
        '/discover/movie',
        'movie',
        page: 2,
      );

      expect(result, isA<Success<PageResult>>());

      final data = (result as Success<PageResult>).data;

      expect(data.items.length, 1);
      expect(data.hasMore, true);
      expect(requests.first.queryParameters['page'], 2);
    });

    test('does not allow pagination beyond page 500', () async {
      final result = await repository.getPage(
        '/discover/movie',
        'movie',
        page: 500,
      );

      expect(result, isA<Success<PageResult>>());

      final data = (result as Success<PageResult>).data;

      expect(data.hasMore, false);
    });
  });

  group('getUpcoming', () {
    test('filters released movies and sorts upcoming movies', () async {
      final today = DateTime.now().toIso8601String().substring(0, 10);

      final tomorrow = DateTime.now()
          .add(const Duration(days: 1))
          .toIso8601String()
          .substring(0, 10);

      final yesterday = DateTime.now()
          .subtract(const Duration(days: 1))
          .toIso8601String()
          .substring(0, 10);

      dio.httpClientAdapter = FakeAdapter((options) {
        return response({
          'results': [
            media(id: 1, date: tomorrow),
            media(id: 2, date: yesterday),
            media(id: 3, date: today),
            media(id: 4, date: ''),
          ],
        });
      });

      final result = await repository.getUpcoming();

      expect(result, isA<Success<List<MediaItem>>>());

      final items = (result as Success<List<MediaItem>>).data;

      expect(items.length, 2);
      expect(items[0].id, 3);
      expect(items[1].id, 1);
    });
  });

  group('getMovie', () {
    test('fetches movie details and parses the response', () async {
      dio.httpClientAdapter = FakeAdapter((options) {
        requests.add(options);
        return response(movieDetails());
      });

      final result = await repository.getMovie(10);

      expect(result, isA<Success<Movie>>());

      final movie = (result as Success<Movie>).data;

      expect(movie.id, 10);
      expect(movie.title, 'Test Movie');
      expect(movie.year, '2026');
      expect(movie.genre, 'Action');
      expect(movie.runtimeMinutes, 150);
      expect(movie.trailer, 'trailer_key');

      expect(requests.first.queryParameters['append_to_response'], 'videos');
    });
  });

  group('findMovie', () {
    test('searches for a movie then fetches its details', () async {
      dio.httpClientAdapter = FakeAdapter((options) {
        requests.add(options);

        if (options.path.contains('search')) {
          return response({
            'results': [
              {'id': 10},
            ],
          });
        }

        return response(movieDetails());
      });

      final result = await repository.findMovie('Test Movie', '2026');

      expect(result, isA<Success<Movie>>());

      final movie = (result as Success<Movie>).data;
      expect(movie.id, 10);

      expect(requests.length, 2);
      expect(requests.first.queryParameters['query'], 'Test Movie');
      expect(requests.first.queryParameters['year'], '2026');
    });

    test('does not send year when year is empty', () async {
      dio.httpClientAdapter = FakeAdapter((options) {
        requests.add(options);

        if (options.path.contains('search')) {
          return response({
            'results': [
              {'id': 10},
            ],
          });
        }

        return response(movieDetails());
      });

      await repository.findMovie('Test Movie', '');

      expect(requests.first.queryParameters.containsKey('year'), isFalse);
    });

    test('returns Failure when movie search has no results', () async {
      dio.httpClientAdapter = FakeAdapter((options) {
        return response({'results': []});
      });

      final result = await repository.findMovie('Unknown Movie', '2026');

      expect(result, isA<Failure<Movie>>());
    });
  });

  group('getUpcomingPage', () {
    test('filters released movies and preserves pagination', () async {
      final today = DateTime.now().toIso8601String().substring(0, 10);

      final tomorrow = DateTime.now()
          .add(const Duration(days: 1))
          .toIso8601String()
          .substring(0, 10);

      final yesterday = DateTime.now()
          .subtract(const Duration(days: 1))
          .toIso8601String()
          .substring(0, 10);

      dio.httpClientAdapter = FakeAdapter((options) {
        requests.add(options);

        return response({
          'total_pages': 5,
          'results': [
            media(id: 1, date: tomorrow),
            media(id: 2, date: yesterday),
            media(id: 3, date: today),
            media(id: 4, date: ''),
          ],
        });
      });

      final result = await repository.getUpcomingPage(2);

      expect(result, isA<Success<PageResult>>());

      final data = (result as Success<PageResult>).data;

      expect(data.items.map((item) => item.id).toList(), [1, 3]);
      expect(data.hasMore, isTrue);
      expect(requests.first.queryParameters['page'], 2);
      expect(requests.first.queryParameters['sort_by'], 'popularity.desc');
      expect(requests.first.queryParameters['with_release_type'], '2|3');
    });
  });

  group('getCount', () {
    test('returns total_results from response', () async {
      dio.httpClientAdapter = FakeAdapter((options) {
        return response({'total_results': 1250});
      });

      final result = await repository.getCount('/discover/movie');

      expect(result, isA<Success<int>>());
      expect((result as Success<int>).data, 1250);
    });

    test('returns zero when total_results is missing', () async {
      dio.httpClientAdapter = FakeAdapter((options) {
        return response({});
      });

      final result = await repository.getCount('/discover/movie');

      expect(result, isA<Success<int>>());
      expect((result as Success<int>).data, 0);
    });
  });

  group('getList parsing', () {
    test('skips people and items without poster images', () async {
      dio.httpClientAdapter = FakeAdapter((options) {
        final person = {
          'id': 10,
          'media_type': 'person',
          'name': 'Test Person',
          'profile_path': '/profile.jpg',
        };

        final noPoster = media(id: 11)..remove('poster_path');

        return response({
          'results': [person, noPoster, media(id: 12)],
        });
      });

      final result = await repository.getList('/trending/all/day', 'movie');

      expect(result, isA<Success<List<MediaItem>>>());

      final items = (result as Success<List<MediaItem>>).data;

      expect(items.length, 1);
      expect(items.first.id, 12);
    });
  });
}
