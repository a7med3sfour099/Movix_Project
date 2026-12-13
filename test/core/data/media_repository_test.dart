import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:movixapp/core/constants/api_endpoints.dart';
import 'package:movixapp/core/data/media_repository.dart';
import 'package:movixapp/core/network/api_service.dart';
import 'package:movixapp/core/network/app_exceptions.dart';
import 'package:movixapp/core/network/result.dart';
import 'package:movixapp/features/home/data/media_item.dart';
import 'package:movixapp/features/home/data/movie_details.dart';

class MockApiService extends Mock implements ApiService {}

void main() {
  late MockApiService api;
  late MediaRepository repository;

  final movieJson = {
    'id': 101,
    'title': 'Test Movie',
    'release_date': '2025-01-15',
    'poster_path': '/poster.jpg',
    'vote_average': 8.0,
    'genre_ids': [28],
  };

  setUp(() {
    api = MockApiService();
    repository = MediaRepository.test(api: api);
  });

  group('MediaRepository', () {

    test('findMovie should return NotFoundException when no results exist', () async {
  when(
    () => api.get<int>(
      any(),
      query: any(named: 'query'),
      cancelToken: any(named: 'cancelToken'),
      parser: any(named: 'parser'),
    ),
  ).thenAnswer((invocation) async {
    final parser =
        invocation.namedArguments[#parser] as int Function(dynamic);

    try {
      return Success(parser({'results': []}));
    } on AppException catch (e) {
      return Failure(e);
    }
  });

  final result = await repository.findMovie('Unknown Movie', '');

  expect(result, isA<Failure<Movie>>());
  expect(result.exceptionOrNull, isA<NotFoundException>());
  expect(result.exceptionOrNull?.debugMessage, 'Movie not found');
});
    test(
      'getList should parse media items and filter invalid entries',
      () async {
        when(
          () => api.get<List<MediaItem>>(
            any(),
            query: any(named: 'query'),
            cancelToken: any(named: 'cancelToken'),
            parser: any(named: 'parser'),
          ),
        ).thenAnswer((invocation) async {
          final parser =
              invocation.namedArguments[#parser]
                  as List<MediaItem> Function(dynamic);

          return Success(
            parser({
              'results': [
                movieJson,
                {
                  'id': 102,
                  'media_type': 'person',
                  'name': 'Actor',
                  'profile_path': '/actor.jpg',
                },
                {'id': 103, 'title': 'No Poster', 'poster_path': null},
              ],
            }),
          );
        });

        final result = await repository.getList(
          ApiEndpoints.popularMovies,
          'movie',
        );

        expect(result, isA<Success<List<MediaItem>>>());
        expect(result.dataOrNull, hasLength(1));
        expect(result.dataOrNull!.first.id, 101);
        expect(result.dataOrNull!.first.title, 'Test Movie');
        expect(result.dataOrNull!.first.year, '2025');

        verify(
          () => api.get<List<MediaItem>>(
            ApiEndpoints.popularMovies,
            query: any(named: 'query'),
            cancelToken: any(named: 'cancelToken'),
            parser: any(named: 'parser'),
          ),
        ).called(1);
      },
    );

    test('getList should return failure when API request fails', () async {
      final exception = NetworkException();

      when(
        () => api.get<List<MediaItem>>(
          any(),
          query: any(named: 'query'),
          cancelToken: any(named: 'cancelToken'),
          parser: any(named: 'parser'),
        ),
      ).thenAnswer((_) async => Failure(exception));

      final result = await repository.getList(
        ApiEndpoints.popularMovies,
        'movie',
      );

      expect(result, isA<Failure<List<MediaItem>>>());
      expect(result.exceptionOrNull, same(exception));
    });

    test('getPage should return items and hasMore correctly', () async {
      when(
        () => api.get<PageResult>(
          any(),
          query: any(named: 'query'),
          cancelToken: any(named: 'cancelToken'),
          parser: any(named: 'parser'),
        ),
      ).thenAnswer((invocation) async {
        final parser =
            invocation.namedArguments[#parser] as PageResult Function(dynamic);

        return Success(
          parser({
            'results': [movieJson],
            'total_pages': 5,
          }),
        );
      });

      final result = await repository.getPage(
        ApiEndpoints.popularMovies,
        'movie',
        page: 2,
      );

      expect(result, isA<Success<PageResult>>());
      expect(result.dataOrNull!.items, hasLength(1));
      expect(result.dataOrNull!.hasMore, isTrue);
    });

    test('getPage should return hasMore false on last page', () async {
      when(
        () => api.get<PageResult>(
          any(),
          query: any(named: 'query'),
          cancelToken: any(named: 'cancelToken'),
          parser: any(named: 'parser'),
        ),
      ).thenAnswer((invocation) async {
        final parser =
            invocation.namedArguments[#parser] as PageResult Function(dynamic);

        return Success(
          parser({
            'results': [movieJson],
            'total_pages': 2,
          }),
        );
      });

      final result = await repository.getPage(
        ApiEndpoints.popularMovies,
        'movie',
        page: 2,
      );

      expect(result.dataOrNull!.hasMore, isFalse);
    });

    test('getMovie should parse movie details', () async {
      when(
        () => api.get<Movie>(
          any(),
          query: any(named: 'query'),
          cancelToken: any(named: 'cancelToken'),
          parser: any(named: 'parser'),
        ),
      ).thenAnswer((invocation) async {
        final parser =
            invocation.namedArguments[#parser] as Movie Function(dynamic);

        return Success(
          parser({
            'id': 101,
            'title': 'Test Movie',
            'overview': 'Movie overview',
            'release_date': '2025-01-15',
            'runtime': 125,
            'vote_average': 8.0,
            'genres': [
              {'id': 28, 'name': 'Action'},
            ],
            'poster_path': '/poster.jpg',
            'videos': {
              'results': [
                {'type': 'Trailer', 'key': 'trailer123'},
              ],
            },
          }),
        );
      });

      final result = await repository.getMovie(101);

      expect(result, isA<Success<Movie>>());
      expect(result.dataOrNull!.id, 101);
      expect(result.dataOrNull!.title, 'Test Movie');
      expect(result.dataOrNull!.genre, 'Action');
      expect(result.dataOrNull!.runtimeMinutes, 125);
      expect(result.dataOrNull!.trailer, 'trailer123');

      verify(
        () => api.get<Movie>(
          ApiEndpoints.movieDetails(101),
          query: any(named: 'query'),
          cancelToken: any(named: 'cancelToken'),
          parser: any(named: 'parser'),
        ),
      ).called(1);
    });

    test('getCount should parse total_results', () async {
      when(
        () => api.get<int>(
          any(),
          query: any(named: 'query'),
          cancelToken: any(named: 'cancelToken'),
          parser: any(named: 'parser'),
        ),
      ).thenAnswer((invocation) async {
        final parser =
            invocation.namedArguments[#parser] as int Function(dynamic);

        return Success(parser({'total_results': 250}));
      });

      final result = await repository.getCount(ApiEndpoints.popularMovies);

      expect(result, isA<Success<int>>());
      expect(result.dataOrNull, 250);
    });

    test('getUpcoming should keep only unreleased movies', () async {
      final today = DateTime.now().toIso8601String().substring(0, 10);
      final tomorrow = DateTime.now()
          .add(const Duration(days: 1))
          .toIso8601String()
          .substring(0, 10);

      when(
        () => api.get<List<MediaItem>>(
          any(),
          query: any(named: 'query'),
          cancelToken: any(named: 'cancelToken'),
          parser: any(named: 'parser'),
        ),
      ).thenAnswer((invocation) async {
        final parser =
            invocation.namedArguments[#parser]
                as List<MediaItem> Function(dynamic);

        return Success(
          parser({
            'results': [
              {...movieJson, 'id': 201, 'release_date': '2020-01-01'},
              {...movieJson, 'id': 202, 'release_date': tomorrow},
              {...movieJson, 'id': 203, 'release_date': today},
            ],
          }),
        );
      });

      final result = await repository.getUpcoming();

      expect(result, isA<Success<List<MediaItem>>>());
      expect(result.dataOrNull!.map((item) => item.id).toList(), [203, 202]);
    });

    test('getUpcoming should propagate API failure', () async {
      final exception = ServerException();

      when(
        () => api.get<List<MediaItem>>(
          any(),
          query: any(named: 'query'),
          cancelToken: any(named: 'cancelToken'),
          parser: any(named: 'parser'),
        ),
      ).thenAnswer((_) async => Failure(exception));

      final result = await repository.getUpcoming();

      expect(result, isA<Failure<List<MediaItem>>>());
      expect(result.exceptionOrNull, same(exception));
    });
  });
}
