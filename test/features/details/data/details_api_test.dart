import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:movixapp/core/network/api_service.dart';
import 'package:movixapp/core/network/result.dart';
import 'package:movixapp/features/details/data/details_api.dart';
import 'package:movixapp/features/details/data/episode_details.dart';
import 'package:movixapp/features/details/data/media_details.dart';
import 'package:movixapp/features/details/data/season_details.dart';

class FakeHttpClientAdapter implements HttpClientAdapter {
  FakeHttpClientAdapter(this.payload);

  final Map<String, dynamic> payload;
  RequestOptions? request;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    request = options;

    return ResponseBody.fromString(
      jsonEncode(payload),
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  group('DetailsApi', () {
    test('requests movie details and maps the response', () async {
      final adapter = FakeHttpClientAdapter({
        'id': 5,
        'title': 'Details API Test',
        'release_date': '2023-01-01',
      });

      final dio = Dio(BaseOptions(baseUrl: 'https://example.test'))
        ..httpClientAdapter = adapter;

      final api = DetailsApi(apiService: ApiService.test(dio: dio));

      final result = await api.getDetails('movie', 5);

      expect(adapter.request?.path, '/movie/5');

      expect(
        adapter.request?.queryParameters['append_to_response'],
        'videos,credits,release_dates',
      );

      expect(
        adapter.request?.queryParameters['include_video_language'],
        'en,null',
      );

      expect(result, isA<Success<MediaDetails>>());

      final details = (result as Success<MediaDetails>).data;

      expect(details.title, 'Details API Test');
      expect(details.id, 5);

      dio.close(force: true);
    });

    test('requests TV aggregate credits and content ratings', () async {
      final adapter = FakeHttpClientAdapter({'id': 6, 'name': 'Series'});

      final dio = Dio(BaseOptions(baseUrl: 'https://example.test'))
        ..httpClientAdapter = adapter;

      final api = DetailsApi(apiService: ApiService.test(dio: dio));

      final result = await api.getDetails('tv', 6);

      expect(result, isA<Success<MediaDetails>>());

      expect(
        adapter.request?.queryParameters['append_to_response'],
        'videos,aggregate_credits,content_ratings',
      );

      dio.close(force: true);
    });

    test('requests episode details with credits and maps response', () async {
      final adapter = FakeHttpClientAdapter({
        'id': 301,
        'name': 'Episode API Test',
        'overview': 'Episode overview',
        'runtime': 45,
        'vote_average': 8.5,
        'credits': {
          'cast': [
            {'id': 1, 'name': 'Actor'},
          ],
        },
      });

      final dio = Dio(BaseOptions(baseUrl: 'https://example.test'))
        ..httpClientAdapter = adapter;

      final api = DetailsApi(apiService: ApiService.test(dio: dio));

      final result = await api.getEpisodeDetails(10, 2, 3);

      expect(adapter.request?.path, '/tv/10/season/2/episode/3');
      expect(adapter.request?.queryParameters['append_to_response'], 'credits');

      expect(result, isA<Success<EpisodeDetails>>());

      final episode = (result as Success<EpisodeDetails>).data;

      expect(episode.id, 301);
      expect(episode.name, 'Episode API Test');
      expect(episode.runtime, 45);
      expect(episode.rating, 8.5);
      expect(episode.cast.single.name, 'Actor');

      dio.close(force: true);
    });

    test('requests season details and maps episodes', () async {
      final adapter = FakeHttpClientAdapter({
        'id': 200,
        'season_number': 2,
        'name': 'Season API Test',
        'overview': 'Season overview',
        'episodes': [
          {
            'id': 301,
            'episode_number': 1,
            'name': 'First Episode',
            'overview': 'First overview',
          },
        ],
      });

      final dio = Dio(BaseOptions(baseUrl: 'https://example.test'))
        ..httpClientAdapter = adapter;

      final api = DetailsApi(apiService: ApiService.test(dio: dio));

      final result = await api.getSeasonDetails(10, 2);

      expect(adapter.request?.path, 'tv/10/season/2');
      expect(adapter.request?.queryParameters['language'], isNotNull);

      expect(result, isA<Success<SeasonDetails>>());

      final season = (result as Success<SeasonDetails>).data;

      expect(season.id, 200);
      expect(season.seasonNumber, 2);
      expect(season.name, 'Season API Test');
      expect(season.episodes.length, 1);
      expect(season.episodes.first.name, 'First Episode');

      dio.close(force: true);
    });
  });
}
