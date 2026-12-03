import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:movixapp/core/network/app_exceptions.dart';
import 'package:movixapp/core/network/result.dart';
import 'package:movixapp/features/actors/cubit/actors_section_cubit.dart';
import 'package:movixapp/features/actors/data/actor.dart';
import 'package:movixapp/features/actors/data/actors_repository.dart';
import 'package:movixapp/features/actors/data/person_details.dart';

class FakeActorsRepository extends ActorsRepository {
  FakeActorsRepository(this.handler);

  final Future<Result<ActorsPage>> Function() handler;

  @override
  Future<Result<ActorsPage>> getPage(
    String path, {
    int page = 1,
    ActorGender gender = ActorGender.all,
    int minItems = 12,
  }) {
    return handler();
  }

  @override
  Future<Result<PersonDetails>> getPerson(int id) {
    throw UnimplementedError();
  }
}

void main() {
  const actorsPage = (items: <Actor>[], hasMore: true, nextPage: 2);

  test('starts loading and emits data on success', () async {
    final repository = FakeActorsRepository(
      () async => const Success<ActorsPage>(actorsPage),
    );

    final cubit = ActorSectionCubit(repository, '/popular');

    await Future<void>.delayed(Duration.zero);

    expect(cubit.state.loading, isFalse);
    expect(cubit.state.error, isNull);
    expect(cubit.state.data, actorsPage);

    await cubit.close();
  });

  test('emits error when repository returns Failure', () async {
    final repository = FakeActorsRepository(
      () async => const Failure<ActorsPage>(UnknownException()),
    );

    final cubit = ActorSectionCubit(repository, '/popular');

    await Future<void>.delayed(Duration.zero);

    expect(cubit.state.loading, isFalse);
    expect(cubit.state.error, 'Something went wrong, try again');
    expect(cubit.state.data, isNull);

    await cubit.close();
  });

  test('emits error when repository throws an exception', () async {
    final repository = FakeActorsRepository(
      () async => throw Exception('Network failure'),
    );

    final cubit = ActorSectionCubit(repository, '/popular');

    await Future<void>.delayed(Duration.zero);

    expect(cubit.state.loading, isFalse);
    expect(cubit.state.error, 'Something went wrong, try again');

    await cubit.close();
  });

  test('does not emit after cubit is closed during loading', () async {
    final completer = Completer<Result<ActorsPage>>();

    final repository = FakeActorsRepository(() => completer.future);

    final cubit = ActorSectionCubit(repository, '/popular');

    await cubit.close();

    completer.complete(const Success<ActorsPage>(actorsPage));

    await Future<void>.delayed(Duration.zero);

    expect(cubit.isClosed, isTrue);
  });
}
