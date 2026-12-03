import 'package:flutter_test/flutter_test.dart';
import 'package:movixapp/features/details/cubit/rating.dart';

void main() {
  group('RatingCubit', () {
    test('uses the default initial rating', () async {
      final cubit = RatingCubit();

      expect(cubit.state, 0);
      await cubit.close();
    });

    test('uses the provided initial rating', () async {
      final cubit = RatingCubit(4);

      expect(cubit.state, 4);
      await cubit.close();
    });

    test('accepts ratings from one through five', () async {
      final cubit = RatingCubit();
      final expectation = expectLater(cubit.stream, emitsInOrder([1, 5]));

      cubit.selectRating(1);
      cubit.selectRating(5);

      await expectation;
      await cubit.close();
    });

    test('ignores ratings outside the valid range', () async {
      final cubit = RatingCubit(3);

      cubit.selectRating(0);
      cubit.selectRating(6);

      expect(cubit.state, 3);
      await cubit.close();
    });
  });
}
