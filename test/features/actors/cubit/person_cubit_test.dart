import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:movixapp/core/network/app_exceptions.dart';
import 'package:movixapp/core/network/result.dart';
import 'package:movixapp/features/actors/cubit/person_cubit.dart';
import 'package:movixapp/features/actors/data/actors_repository.dart';
import 'package:movixapp/features/actors/data/person_details.dart';

class FakePersonRepository extends ActorsRepository {
  FakePersonRepository(this.handler);

  final Future<Result<PersonDetails>> Function(int id) handler;

  @override
  Future<Result<PersonDetails>> getPerson(int id) {
    return handler(id);
  }
}

const testPerson = PersonDetails(
  id: 10,
  name: 'Test Actor',
  birthday: '1990-01-01',
  deathday: null,
  birthplace: 'Cairo, Egypt',
  biography: 'Test biography',
  image: null,
  popularity: 25,
  aliases: [],
  photos: [],
  movies: [],
  tvShows: [],
);

void main() {
  group('PersonCubit', () {
    test('starts with loading state', () async {
      final repository = FakePersonRepository(
        (_) async => const Success<PersonDetails>(testPerson),
      );

      final cubit = PersonCubit(10, repository: repository);

      expect(cubit.state.loading, isTrue);
      expect(cubit.state.person, isNull);

      await cubit.close();
    });

    test('loads person successfully', () async {
      var requestedId = 0;

      final repository = FakePersonRepository((id) async {
        requestedId = id;
        return const Success<PersonDetails>(testPerson);
      });

      final cubit = PersonCubit(10, repository: repository);

      await cubit.load();

      expect(requestedId, 10);
      expect(cubit.state.loading, isFalse);
      expect(cubit.state.error, isNull);
      expect(cubit.state.person, testPerson);

      await cubit.close();
    });

    test('emits error when repository returns Failure', () async {
      final repository = FakePersonRepository(
        (_) async => const Failure<PersonDetails>(UnknownException()),
      );

      final cubit = PersonCubit(10, repository: repository);

      await cubit.load();

      expect(cubit.state.loading, isFalse);
      expect(cubit.state.error, 'Something went wrong, try again');
      expect(cubit.state.person, isNull);

      await cubit.close();
    });

    test('emits error when repository throws exception', () async {
      final repository = FakePersonRepository(
        (_) async => throw Exception('Network failure'),
      );

      final cubit = PersonCubit(10, repository: repository);

      await cubit.load();

      expect(cubit.state.loading, isFalse);
      expect(cubit.state.error, 'Something went wrong, try again');

      await cubit.close();
    });

    test('does not emit after cubit is closed during loading', () async {
      final completer = Completer<Result<PersonDetails>>();

      final repository = FakePersonRepository((_) => completer.future);

      final cubit = PersonCubit(10, repository: repository);

      final loading = cubit.load();

      await cubit.close();

      completer.complete(const Success<PersonDetails>(testPerson));

      await loading;

      expect(cubit.isClosed, isTrue);
    });
  });
}
