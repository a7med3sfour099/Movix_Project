import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:movixapp/core/constants/api_endpoints.dart';
import 'package:movixapp/core/network/api_service.dart';
import 'package:movixapp/core/network/app_exceptions.dart';
import 'package:movixapp/core/network/result.dart';
import 'package:movixapp/core/services/genres_service.dart';

class MockApiService extends Mock implements ApiService {}

void main() {
  late MockApiService api;
  late GenresService service;

  const movieResponse = {
    'genres': [
      {'id': 28, 'name': 'Action'},
      {'id': 12, 'name': 'Adventure'},
    ],
  };

  const tvResponse = {
    'genres': [
      {'id': 18, 'name': 'Drama'},
      {'id': 35, 'name': 'Comedy'},
    ],
  };

  setUp(() {
    api = MockApiService();
    service = GenresService.test(api: api);
  });

  tearDown(() async {
    await service.close();
  });

  void stubSuccessfulRequests() {
    when(
      () => api.get<GenreMap>(
        any(),
        query: any(named: 'query'),
        parser: any(named: 'parser'),
      ),
    ).thenAnswer((invocation) async {
      final path = invocation.positionalArguments.first as String;
      final parser =
          invocation.namedArguments[#parser] as GenreMap Function(dynamic);

      final response = path == ApiEndpoints.movieGenres
          ? movieResponse
          : tvResponse;

      return Success(parser(response));
    });
  }

  group('GenresService', () {
    test('should start with an empty state', () {
      expect(service.state, isEmpty);
      expect(service.forType('movie'), isEmpty);
      expect(service.forType('tv'), isEmpty);
    });

    test('should load movie and TV genres successfully', () async {
      stubSuccessfulRequests();

      final result = await service.ensureLoaded();

      expect(result, isA<Success<void>>());
      expect(service.forType('movie'), {28: 'Action', 12: 'Adventure'});
      expect(service.forType('tv'), {18: 'Drama', 35: 'Comedy'});

      expect(service.state['movie'], service.forType('movie'));
      expect(service.state['tv'], service.forType('tv'));
    });

    test('should not request genres again after successful loading', () async {
      stubSuccessfulRequests();

      await service.ensureLoaded();
      await service.ensureLoaded();

      verify(
        () => api.get<GenreMap>(
          ApiEndpoints.movieGenres,
          query: {'language': 'en-US'},
          parser: any(named: 'parser'),
        ),
      ).called(1);

      verify(
        () => api.get<GenreMap>(
          ApiEndpoints.tvGenres,
          query: {'language': 'en-US'},
          parser: any(named: 'parser'),
        ),
      ).called(1);
    });

    test('should return failure when movie genres request fails', () async {
      final exception = NetworkException();

      when(
        () => api.get<GenreMap>(
          any(),
          query: any(named: 'query'),
          parser: any(named: 'parser'),
        ),
      ).thenAnswer((_) async => Failure(exception));

      final result = await service.ensureLoaded();

      expect(result, isA<Failure<void>>());
      expect(result.exceptionOrNull, same(exception));
      expect(service.state, isEmpty);

      verify(
        () => api.get<GenreMap>(
          ApiEndpoints.movieGenres,
          query: {'language': 'en-US'},
          parser: any(named: 'parser'),
        ),
      ).called(1);

      verifyNever(
        () => api.get<GenreMap>(
          ApiEndpoints.tvGenres,
          parser: any(named: 'parser'),
        ),
      );
    });

    test('should return failure when TV genres request fails', () async {
      final exception = ServerException();

      when(
        () => api.get<GenreMap>(
          any(),
          query: any(named: 'query'),
          parser: any(named: 'parser'),
        ),
      ).thenAnswer((invocation) async {
        final path = invocation.positionalArguments.first as String;

        if (path == ApiEndpoints.movieGenres) {
          return const Success({28: 'Action'});
        }

        return Failure(exception);
      });

      final result = await service.ensureLoaded();

      expect(result, isA<Failure<void>>());
      expect(result.exceptionOrNull, same(exception));
      expect(service.state, isEmpty);
    });

    test('should share the same future for concurrent requests', () async {
      final completer = Completer<Result<GenreMap>>();

      when(
        () => api.get<GenreMap>(
          any(),
          query: any(named: 'query'),
          parser: any(named: 'parser'),
        ),
      ).thenAnswer((_) => completer.future);

      final firstRequest = service.ensureLoaded();
      final secondRequest = service.ensureLoaded();

      expect(identical(firstRequest, secondRequest), isTrue);

      completer.complete(const Success({28: 'Action'}));

      final results = await Future.wait([firstRequest, secondRequest]);

      expect(results, everyElement(isA<Success<void>>()));

      verify(
        () => api.get<GenreMap>(
          ApiEndpoints.movieGenres,
          query: {'language': 'en-US'},
          parser: any(named: 'parser'),
        ),
      ).called(1);

      verify(
        () => api.get<GenreMap>(
          ApiEndpoints.tvGenres,
          query: {'language': 'en-US'},
          parser: any(named: 'parser'),
        ),
      ).called(1);
    });

    test('should return genre name by type and ID', () {
      service.setGenresForTesting(movies: {28: 'Action'}, tv: {18: 'Drama'});

      expect(service.nameFor('movie', 28), 'Action');
      expect(service.nameFor('tv', 18), 'Drama');
      expect(service.nameFor('movie', 999), isNull);
      expect(service.nameFor('unknown', 28), isNull);
    });

    test('should return null when genre ID is null', () {
      service.setGenresForTesting(movies: {28: 'Action'}, tv: {});

      expect(service.nameFor('movie', null), isNull);
    });

    test('should return empty genres for unknown type', () {
      service.setGenresForTesting(movies: {28: 'Action'}, tv: {});

      expect(service.forType('unknown'), isEmpty);
    });
  });
}
