import 'package:flutter_test/flutter_test.dart';
import 'package:movixapp/features/actors/cubit/profile_tab_cubit.dart';

void main() {
  group('ProfileTabCubit', () {
    test('starts with the first tab selected', () async {
      final cubit = ProfileTabCubit();

      expect(cubit.state, 0);

      await cubit.close();
    });

    test('selects another tab', () async {
      final cubit = ProfileTabCubit();

      cubit.select(1);

      expect(cubit.state, 1);

      await cubit.close();
    });

    test('updates selected tab multiple times', () async {
      final cubit = ProfileTabCubit();

      cubit.select(1);
      cubit.select(2);
      cubit.select(0);

      expect(cubit.state, 0);

      await cubit.close();
    });

    test('emits selected tab changes', () async {
      final cubit = ProfileTabCubit();

      final expectation = expectLater(cubit.stream, emitsInOrder([1, 2, 0]));

      cubit.select(1);
      cubit.select(2);
      cubit.select(0);

      await expectation;
      await cubit.close();
    });
  });
}
