import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:movixapp/core/network/api_service.dart';
import 'package:movixapp/core/network/result.dart';
import 'package:movixapp/features/details/data/related_media_api.dart';
import 'package:movixapp/features/home/data/media_item.dart';

void main() {
  late Dio dio;
  late RelatedMediaApi api;
  late RequestOptions capturedRequest;
  late Map<String, dynamic> responseData;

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

    api = RelatedMediaApi(api: ApiService.test(dio: dio));
  });

  tearDown(() {
    dio.close(force: true);
  });

  group('RelatedMediaApi', () {
    test('gets movie collection and preserves API order', () async {
      responseData = {
        'id': 10,
        'parts': [
          {
            'id': 102,
            'title': 'Second Movie',
            'release_date': '2020-01-01',
            'poster_path': '/second.jpg',
          },
          {
            'id': 101,
            'title': 'First Movie',
            'release_date': '2000-01-01',
            'poster_path': '/first.jpg',
          },
        ],
      };

      final result = await api.getMovieCollection(10);

      expect(result, isA<Success<List<MediaItem>>>());
      expect(capturedRequest.path, endsWith('collection/10'));

      final items = (result as Success<List<MediaItem>>).data;

      expect(items.length, 2);
      expect(items[0].id, 102);
      expect(items[1].id, 101);
      expect(items.every((item) => item.type == 'movie'), isTrue);
    });

    test('ignores collection items without posters', () async {
      responseData = {
        'parts': [
          {'id': 1, 'title': 'With Poster', 'poster_path': '/poster.jpg'},
          {'id': 2, 'title': 'Without Poster', 'poster_path': null},
        ],
      };

      final result = await api.getMovieCollection(10);
      final items = (result as Success<List<MediaItem>>).data;

      expect(items.length, 1);
      expect(items.single.id, 1);
    });

    test('passes CancelToken to the collection request', () async {
      responseData = {'parts': []};

      final token = CancelToken();

      await api.getMovieCollection(10, cancelToken: token);

      expect(capturedRequest.cancelToken, same(token));
    });

    test('returns empty list when collection has no parts', () async {
      responseData = {'id': 10, 'parts': []};

      final result = await api.getMovieCollection(10);

      expect(result, isA<Success<List<MediaItem>>>());
      expect((result as Success<List<MediaItem>>).data, isEmpty);
    });
  });
}
