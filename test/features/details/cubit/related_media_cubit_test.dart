import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:movixapp/core/network/app_exceptions.dart';
import 'package:movixapp/core/network/result.dart';
import 'package:movixapp/features/details/cubit/related_media_cubit.dart';
import 'package:movixapp/features/details/data/media_details.dart';
import 'package:movixapp/features/details/data/related_media_data.dart';
import 'package:movixapp/features/details/data/related_media_repository.dart';
import 'package:movixapp/features/home/data/media_item.dart';

class FakeRelatedMediaRepository extends RelatedMediaRepository {
  RelatedMediaData result = const RelatedMediaData();

  Completer<Result<RelatedMediaData>>? completer;

  int calls = 0;
  CancelToken? receivedToken;

  @override
  Future<Result<RelatedMediaData>> getRelatedMedia({
    required MediaDetails details,
    CancelToken? cancelToken,
  }) {
    calls++;
    receivedToken = cancelToken;

    if (completer != null) return completer!.future;

    return Future.value(Success(result));
  }
}

const testDetails = MediaDetails(
  id: 10,
  type: 'movie',
  title: 'Test Movie',
  overview: '',
  date: '',
  year: '',
  rating: '8.0',
  rawRating: 8,
  voteCount: 100,
  certification: '',
  language: '',
  genres: [],
  poster: null,
  backdrop: null,
  trailerKey: null,
  cast: [],
  status: '',
  collectionId: 50,
);

MediaItem makeItem(int id) {
  return MediaItem(
    id: id,
    title: 'Movie $id',
    year: '2024',
    date: '2024-01-01',
    type: 'movie',
    rating: '8.0',
  );
}

void main() {
  group('RelatedMediaCubit', () {
    late FakeRelatedMediaRepository repository;
    late RelatedMediaCubit cubit;

    setUp(() {
      repository = FakeRelatedMediaRepository();
      cubit = RelatedMediaCubit(details: testDetails, repository: repository);
    });

    tearDown(() async {
      await cubit.close();
    });

    test('loads related movies successfully', () async {
      repository.result = RelatedMediaData(
        movies: [makeItem(20), makeItem(30)],
      );

      await cubit.load();

      expect(cubit.state.loading, false);
      expect(cubit.state.error, isNull);
      expect(cubit.state.data.movies.map((e) => e.id), [20, 30]);
      expect(repository.calls, 1);
    });

    test('loads related seasons successfully', () async {
      repository.result = const RelatedMediaData();

      await cubit.load();

      expect(cubit.state.hasLoaded, true);
      expect(cubit.state.data.seasons, isEmpty);
      expect(cubit.state.isEmpty, true);
    });

    test('emits empty state when there are no related items', () async {
      repository.result = const RelatedMediaData();

      await cubit.load();

      expect(cubit.state.isEmpty, true);
      expect(cubit.state.data.isEmpty, true);
      expect(cubit.state.error, isNull);
    });

    test('emits error when loading fails', () async {
      repository.completer = null;

      // Use a repository result that returns a failure.
      final failingRepository = _FailingRepository();
      final failingCubit = RelatedMediaCubit(
        details: testDetails,
        repository: failingRepository,
      );

      await failingCubit.load();

      expect(failingCubit.state.loading, false);
      expect(failingCubit.state.error, isA<NetworkException>());
      expect(failingCubit.state.data.isEmpty, true);

      await failingCubit.close();
    });

    test('retry requests related media again', () async {
      final failingRepository = _RetryRepository();
      final retryCubit = RelatedMediaCubit(
        details: testDetails,
        repository: failingRepository,
      );

      await retryCubit.load();
      expect(retryCubit.state.error, isA<NetworkException>());

      await retryCubit.retry();

      expect(failingRepository.calls, 2);
      expect(retryCubit.state.hasItems, true);
      expect(retryCubit.state.data.movies.single.id, 20);
      expect(retryCubit.state.error, isNull);

      await retryCubit.close();
    });

    test('passes a CancelToken to repository', () async {
      await cubit.load();

      expect(repository.receivedToken, isNotNull);
    });

    test('cancels the previous request when loading again', () async {
      final firstCompleter = Completer<Result<RelatedMediaData>>();
      repository.completer = firstCompleter;

      final firstRequest = cubit.load();
      final firstToken = repository.receivedToken;

      repository.completer = null;
      repository.result = RelatedMediaData(movies: [makeItem(30)]);

      await cubit.load();

      expect(firstToken?.isCancelled, true);
      expect(cubit.state.data.movies.single.id, 30);

      firstCompleter.complete(
        RelatedMediaData(movies: [makeItem(20)]).letSuccess(),
      );

      await firstRequest;

      expect(cubit.state.data.movies.single.id, 30);
    });

    test('initial state is not considered empty', () {
      expect(cubit.state.hasLoaded, false);
      expect(cubit.state.isEmpty, false);
    });
  });
}

class _FailingRepository extends RelatedMediaRepository {
  @override
  Future<Result<RelatedMediaData>> getRelatedMedia({
    required MediaDetails details,
    CancelToken? cancelToken,
  }) async {
    return Failure(const NetworkException());
  }
}

class _RetryRepository extends RelatedMediaRepository {
  int calls = 0;

  @override
  Future<Result<RelatedMediaData>> getRelatedMedia({
    required MediaDetails details,
    CancelToken? cancelToken,
  }) async {
    calls++;

    if (calls == 1) {
      return Failure(const NetworkException());
    }

    return Success(RelatedMediaData(movies: [makeItem(20)]));
  }
}

extension on RelatedMediaData {
  Success<RelatedMediaData> letSuccess() => Success(this);
}
