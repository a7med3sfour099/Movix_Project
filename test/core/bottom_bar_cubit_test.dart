import 'package:flutter_test/flutter_test.dart';
import 'package:movixapp/core/bottom_bar_cubit.dart';

void main() {
  group('BottomBarCubit', () {
    late BottomBarCubit cubit;

    setUp(() {
      cubit = BottomBarCubit();
    });

    tearDown(() {
      cubit.close();
    });

    test('should have initial state equal to zero', () {
      expect(cubit.state, 0);
    });

    test('should emit selected index', () {
      expectLater(cubit.stream, emits(2));

      cubit.selectItem(2);
    });

    test('should emit multiple selected indexes in order', () {
      expectLater(cubit.stream, emitsInOrder([1, 3, 0]));

      cubit.selectItem(1);
      cubit.selectItem(3);
      cubit.selectItem(0);
    });

    test('should not emit when selecting the current index', () async {
      cubit.selectItem(1);

      expect(cubit.state, 1);

      var emissionCount = 0;
      final subscription = cubit.stream.listen((_) {
        emissionCount++;
      });

      cubit.selectItem(1);

      await Future<void>.delayed(Duration.zero);

      expect(cubit.state, 1);
      expect(emissionCount, 0);

      await subscription.cancel();
    });
  });
}
