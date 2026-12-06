import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:movixapp/core/network/api_service.dart';
import 'package:movixapp/core/network/app_exceptions.dart';
import 'package:movixapp/core/network/result.dart';
import 'package:movixapp/features/home/data/media_item.dart';
import 'package:movixapp/features/recommendations/data/recommendation_api.dart';

void main() {
  late Dio dio;
  late ApiService apiService;
  late RecommendationApi recommendationApi;
  late RequestOptions capturedRequest;

  final responseData = {
    'results': [
      {
        'id': 101,
        'title': 'Recommended Movie',
        'release_date': '2024-05-10',
        'vote_average': 8.25,
        'genre_ids': [28],
        'poster_path': '/poster.jpg',
      },
      {
        'id': 102,
        'title': 'Movie Without Poster',
        'release_date': '2023-01-01',
        'vote_average': 7.5,
        'poster_path': null,
      },
    ],
  };

  setUp(() {
    dio = Dio(BaseOptions(baseUrl: 'https://example.com/3/'));

    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          capturedRequest = options;

          handler.resolve(
            Response(requestOptions: options, data: responseData),
          );
        },
      ),
    );

    apiService = ApiService.test(dio: dio);
    recommendationApi = RecommendationApi(api: apiService);
  });

  tearDown(() {
    dio.close();
  });

  group('RecommendationApi', () {
    test('gets movie recommendations successfully', () async {
      final result = await recommendationApi.getMovieRecommendations(550);

      expect(result, isA<Success<List<MediaItem>>>());

      if (result is Success<List<MediaItem>>) {
        expect(result.data.length, 1);

        final movie = result.data.first;

        expect(movie.id, 101);
        expect(movie.title, 'Recommended Movie');
        expect(movie.year, '2024');
        expect(movie.type, 'movie');
        expect(movie.genreId, 28);
        expect(movie.image, isNotNull);
      }

      expect(capturedRequest.path, endsWith('movie/550/recommendations'));
      expect(capturedRequest.method, 'GET');
      expect(capturedRequest.queryParameters['page'], 1);
      expect(capturedRequest.queryParameters['include_adult'], false);
    });

    test('gets TV recommendations successfully', () async {
      final result = await recommendationApi.getTvRecommendations(1399);

      expect(result, isA<Success<List<MediaItem>>>());

      if (result is Success<List<MediaItem>>) {
        expect(result.data.length, 1);

        final tvShow = result.data.first;

        expect(tvShow.id, 101);
        expect(tvShow.type, 'tv');
      }

      expect(capturedRequest.path, endsWith('tv/1399/recommendations'));
      expect(capturedRequest.method, 'GET');
      expect(capturedRequest.queryParameters['page'], 1);
      expect(capturedRequest.queryParameters['include_adult'], false);
    });

    test('ignores items without poster path', () async {
      final result = await recommendationApi.getMovieRecommendations(550);

      expect(result, isA<Success<List<MediaItem>>>());

      if (result is Success<List<MediaItem>>) {
        expect(result.data.length, 1);
        expect(result.data.every((item) => item.image != null), true);
      }
    });

    test('passes CancelToken to API request', () async {
      final cancelToken = CancelToken();

      await recommendationApi.getMovieRecommendations(
        550,
        cancelToken: cancelToken,
      );

      expect(capturedRequest.cancelToken, same(cancelToken));
    });

    test('returns Failure when API request fails', () async {
      dio.interceptors.clear();

      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            handler.reject(
              DioException(
                requestOptions: options,
                type: DioExceptionType.connectionError,
                message: 'Connection failed',
              ),
            );
          },
        ),
      );

      final result = await recommendationApi.getMovieRecommendations(550);

      expect(result, isA<Failure<List<MediaItem>>>());

      if (result is Failure<List<MediaItem>>) {
        expect(result.exceptionOrNull, isA<NetworkException>());
      }
    });

    test('returns ParsingException when response format is invalid', () async {
      dio.interceptors.clear();

      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            handler.resolve(
              Response(requestOptions: options, data: {'results': 'invalid'}),
            );
          },
        ),
      );

      final result = await recommendationApi.getMovieRecommendations(550);

      expect(result, isA<Failure<List<MediaItem>>>());

      if (result is Failure<List<MediaItem>>) {
        expect(result.exceptionOrNull, isA<ParsingException>());
      }
    });
  });
}
