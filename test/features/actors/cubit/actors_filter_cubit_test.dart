import 'package:flutter_test/flutter_test.dart';
import 'package:movixapp/features/actors/cubit/actors_filter_cubit.dart';
import 'package:movixapp/features/actors/data/actor.dart';
import 'package:movixapp/features/actors/data/actor_sort.dart';

void main() {
  group('ActorsFiltersState', () {
    test('uses default values', () {
      const state = ActorsFiltersState();

      expect(state.gender, ActorGender.all);
      expect(state.sort, ActorSort.popular);
    });

    test('copyWith updates gender without changing sort', () {
      const state = ActorsFiltersState();

      final updated = state.copyWith(gender: ActorGender.female);

      expect(updated.gender, ActorGender.female);
      expect(updated.sort, ActorSort.popular);
    });

    test('copyWith updates sort without changing gender', () {
      const state = ActorsFiltersState(gender: ActorGender.male);

      final updated = state.copyWith(sort: ActorSort.trendingDay);

      expect(updated.gender, ActorGender.male);
      expect(updated.sort, ActorSort.trendingDay);
    });

    test('copyWith keeps existing values when arguments are null', () {
      const state = ActorsFiltersState(
        gender: ActorGender.female,
        sort: ActorSort.trendingWeek,
      );

      final updated = state.copyWith();

      expect(updated.gender, ActorGender.female);
      expect(updated.sort, ActorSort.trendingWeek);
    });

    test('states with same values are equal', () {
      const first = ActorsFiltersState(
        gender: ActorGender.male,
        sort: ActorSort.trendingDay,
      );

      const second = ActorsFiltersState(
        gender: ActorGender.male,
        sort: ActorSort.trendingDay,
      );

      expect(first, second);
      expect(first.hashCode, second.hashCode);
    });

    test('states with different values are not equal', () {
      const first = ActorsFiltersState();
      const second = ActorsFiltersState(gender: ActorGender.female);

      expect(first, isNot(second));
    });
  });

  group('ActorsFiltersCubit', () {
    test('starts with the provided sort', () async {
      final cubit = ActorsFiltersCubit(ActorSort.trendingWeek);

      expect(cubit.state.gender, ActorGender.all);
      expect(cubit.state.sort, ActorSort.trendingWeek);

      await cubit.close();
    });

    test('setGender updates gender', () async {
      final cubit = ActorsFiltersCubit(ActorSort.popular);

      final expectation = expectLater(
        cubit.stream,
        emits(
          const ActorsFiltersState(
            gender: ActorGender.female,
            sort: ActorSort.popular,
          ),
        ),
      );

      cubit.setGender(ActorGender.female);

      await expectation;
      await cubit.close();
    });

    test('setSort updates sort', () async {
      final cubit = ActorsFiltersCubit(ActorSort.popular);

      final expectation = expectLater(
        cubit.stream,
        emits(
          const ActorsFiltersState(
            gender: ActorGender.all,
            sort: ActorSort.trendingDay,
          ),
        ),
      );

      cubit.setSort(ActorSort.trendingDay);

      await expectation;
      await cubit.close();
    });

    test('preserves gender when sort changes', () async {
      final cubit = ActorsFiltersCubit(ActorSort.popular);

      cubit.setGender(ActorGender.male);
      cubit.setSort(ActorSort.trendingWeek);

      expect(cubit.state.gender, ActorGender.male);
      expect(cubit.state.sort, ActorSort.trendingWeek);

      await cubit.close();
    });
  });
}
