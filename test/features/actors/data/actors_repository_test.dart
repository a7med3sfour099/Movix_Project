import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:movixapp/core/network/api_service.dart';
import 'package:movixapp/core/network/app_exceptions.dart';
import 'package:movixapp/core/network/result.dart';
import 'package:movixapp/features/actors/data/actor.dart';
import 'package:movixapp/features/actors/data/actors_repository.dart';

class FakeHttpClientAdapter implements HttpClientAdapter {
  FakeHttpClientAdapter(this.handler);

  final ResponseBody Function(RequestOptions options) handler;
  final List<RequestOptions> requests = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    return handler(options);
  }

  @override
  void close({bool force = false}) {}
}

Map<String, dynamic> actorJson({
  required int id,
  String name = 'Test Actor',
  String department = 'Acting',
  int gender = 1,
  String? profilePath = '/actor.jpg',
}) {
  return {
    'id': id,
    'name': name,
    'known_for_department': department,
    'gender': gender,
    'popularity': 20.5,
    'profile_path': profilePath,
    'known_for': [
      {'title': 'Test Movie'},
    ],
  };
}

ResponseBody jsonResponse(Map<String, dynamic> data, {int statusCode = 200}) {
  return ResponseBody.fromString(
    jsonEncode(data),
    statusCode,
    headers: {
      Headers.contentTypeHeader: ['application/json'],
    },
  );
}

void main() {
  late FakeHttpClientAdapter adapter;
  late ActorsRepository repository;

  void setup(ResponseBody Function(RequestOptions options) handler) {
    adapter = FakeHttpClientAdapter(handler);

    final dio = Dio(BaseOptions(baseUrl: 'https://api.themoviedb.org/3/'));

    dio.httpClientAdapter = adapter;

    repository = ActorsRepository(apiService: ApiService.test(dio: dio));
  }

  group('ActorsRepository.getPage', () {
    test('returns only valid actors matching the gender filter', () async {
      setup(
        (_) => jsonResponse({
          'page': 1,
          'total_pages': 1,
          'results': [
            actorJson(id: 1, gender: 1),
            actorJson(id: 2, gender: 2),
            actorJson(id: 3, department: 'Directing'),
            actorJson(id: 4, profilePath: null),
          ],
        }),
      );

      final result = await repository.getPage(
        'person/popular',
        gender: ActorGender.female,
        minItems: 1,
      );

      expect(result, isA<Success<ActorsPage>>());

      final data = (result as Success<ActorsPage>).data;

      expect(data.items.length, 1);
      expect(data.items.first.id, 1);
      expect(data.items.first.gender, 1);
      expect(data.hasMore, isFalse);
      expect(adapter.requests.length, 1);
    });

    test('loads more pages until minItems is reached', () async {
      setup((options) {
        final page = options.queryParameters['page'] as int;

        if (page == 1) {
          return jsonResponse({
            'page': 1,
            'total_pages': 3,
            'results': [actorJson(id: 1), actorJson(id: 2)],
          });
        }

        return jsonResponse({
          'page': 2,
          'total_pages': 3,
          'results': [actorJson(id: 3)],
        });
      });

      final result = await repository.getPage('person/popular', minItems: 3);

      expect(result, isA<Success<ActorsPage>>());

      final data = (result as Success<ActorsPage>).data;

      expect(data.items.map((actor) => actor.id).toList(), [1, 2, 3]);
      expect(data.hasMore, isTrue);
      expect(data.nextPage, 3);
      expect(adapter.requests.length, 2);
    });

    test('removes duplicate actors across pages', () async {
      setup((options) {
        final page = options.queryParameters['page'] as int;

        return jsonResponse({
          'page': page,
          'total_pages': 2,
          'results': page == 1
              ? [actorJson(id: 1), actorJson(id: 2)]
              : [actorJson(id: 2), actorJson(id: 3)],
        });
      });

      final result = await repository.getPage('person/popular', minItems: 3);

      final data = (result as Success<ActorsPage>).data;

      expect(data.items.map((actor) => actor.id).toList(), [1, 2, 3]);
      expect(adapter.requests.length, 2);
    });

    test('does not make more than five requests', () async {
      setup((options) {
        final page = options.queryParameters['page'] as int;

        return jsonResponse({
          'page': page,
          'total_pages': 10,
          'results': [actorJson(id: page)],
        });
      });

      final result = await repository.getPage('person/popular', minItems: 10);

      expect(result, isA<Success<ActorsPage>>());

      final data = (result as Success<ActorsPage>).data;

      expect(adapter.requests.length, 5);
      expect(data.items.length, 5);
      expect(data.nextPage, 6);
      expect(data.hasMore, isTrue);
    });

    test('returns Failure when API request fails', () async {
      setup(
        (_) => jsonResponse({
          'status_message': 'Internal Server Error',
        }, statusCode: 500),
      );

      final result = await repository.getPage('person/popular', minItems: 1);

      expect(result, isA<Failure<ActorsPage>>());

      final failure = result as Failure<ActorsPage>;

      expect(failure.exception, isA<ServerException>());
      expect(adapter.requests.length, 1);
    });

    test('returns empty data when no valid actors are found', () async {
      setup(
        (_) => jsonResponse({
          'page': 1,
          'total_pages': 1,
          'results': [
            actorJson(id: 1, profilePath: null),
            actorJson(id: 2, department: 'Directing'),
          ],
        }),
      );

      final result = await repository.getPage('person/popular');

      expect(result, isA<Success<ActorsPage>>());

      final data = (result as Success<ActorsPage>).data;

      expect(data.items, isEmpty);
      expect(data.hasMore, isFalse);
      expect(data.nextPage, 2);
    });

    test('sends the correct pagination query parameters', () async {
      setup(
        (_) => jsonResponse({
          'page': 4,
          'total_pages': 4,
          'results': [actorJson(id: 1)],
        }),
      );

      await repository.getPage('person/popular', page: 4, minItems: 1);

      final request = adapter.requests.first;

      expect(request.queryParameters['page'], 4);
      expect(request.queryParameters['include_adult'], false);
      expect(request.path, contains('person/popular'));
    });
  });
}
