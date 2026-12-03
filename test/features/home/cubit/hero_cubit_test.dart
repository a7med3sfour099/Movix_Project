import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:movixapp/core/network/app_exceptions.dart';
import 'package:movixapp/core/network/result.dart';
import 'package:movixapp/features/home/cubit/hero_cubit.dart';
import 'package:movixapp/features/home/cubit/hero_state.dart';
import 'package:movixapp/features/home/data/movie_details.dart';

void main() {
  final movie = Movie(
    id: 1,
    title: 'The Odyssey',
    story: 'Test story',
    year: '2026',
    genre: 'Adventure',
    time: '2h 30m',
    rating: '8.5',
  );

  group('HeroCubit', () {
    test('initial state should be HeroInitial', () async {
      final cubit = HeroCubit(findMovie: (_, _) async => Success(movie));

      expect(cubit.state, isA<HeroInitial>());

      await cubit.close();
    });

    test('should emit Loading then Loaded on success', () async {
      String? requestedName;
      String? requestedYear;

      final cubit = HeroCubit(
        findMovie: (name, year) async {
          requestedName = name;
          requestedYear = year;
          return Success(movie);
        },
      );

      final expectation = expectLater(
        cubit.stream,
        emitsInOrder([
          isA<HeroLoading>(),
          isA<HeroLoaded>().having(
            (state) => state.movie,
            'movie',
            same(movie),
          ),
        ]),
      );

      await cubit.loadMovie();
      await expectation;

      expect(requestedName, 'The Odyssey');
      expect(requestedYear, '2026');

      await cubit.close();
    });

    test('should emit Loading then Failure on error', () async {
      final cubit = HeroCubit(
        findMovie: (_, _) async =>
            const Failure(NetworkException(userMessage: 'Network error')),
      );

      final expectation = expectLater(
        cubit.stream,
        emitsInOrder([
          isA<HeroLoading>(),
          isA<HeroFailure>().having(
            (state) => state.message,
            'message',
            'Network error',
          ),
        ]),
      );

      await cubit.loadMovie();
      await expectation;
      await cubit.close();
    });

    test('should not emit after cubit is closed', () async {
      final completer = Completer<Result<Movie>>();

      final cubit = HeroCubit(findMovie: (_, _) => completer.future);

      final loadingFuture = cubit.loadMovie();

      expect(cubit.state, isA<HeroLoading>());

      await cubit.close();

      completer.complete(Success(movie));
      await loadingFuture;

      expect(cubit.state, isA<HeroLoading>());
    });
  });
}
