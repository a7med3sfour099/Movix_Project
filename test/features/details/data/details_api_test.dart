import 'dart:typed_data';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:movixapp/features/details/data/details_api.dart';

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
    final api = DetailsApi(dio: dio);

    final details = await api.getDetails('movie', 5);

    expect(adapter.request?.path, '/movie/5');
    expect(adapter.request?.queryParameters['append_to_response'],
        'videos,credits,release_dates');
    expect(adapter.request?.queryParameters['include_video_language'], 'en,null');
    expect(details.title, 'Details API Test');
    expect(details.id, 5);
  });

  test('requests TV aggregate credits and content ratings', () async {
    final adapter = FakeHttpClientAdapter({'id': 6, 'name': 'Series'});
    final dio = Dio(BaseOptions(baseUrl: 'https://example.test'))
      ..httpClientAdapter = adapter;

    await DetailsApi(dio: dio).getDetails('tv', 6);

    expect(
      adapter.request?.queryParameters['append_to_response'],
      'videos,aggregate_credits,content_ratings',
    );
  });
}
