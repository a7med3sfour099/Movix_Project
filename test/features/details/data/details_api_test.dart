import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:movixapp/core/network/api_service.dart';
import 'package:movixapp/core/network/result.dart';
import 'package:movixapp/features/details/data/details_api.dart';
import 'package:movixapp/features/details/data/media_details.dart';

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
}
