import 'package:flutter_test/flutter_test.dart';
import 'package:movixapp/features/home/cubit/home_tab_cubit.dart';

void main() {
  group('HomeTabCubit', () {
    late HomeTabCubit cubit;

    setUp(() {
      cubit = HomeTabCubit();
    });

    tearDown(() {
      cubit.close();
    });

    test('initial state should be 0', () {
      expect(cubit.state, 0);
    });

    test('selectTab should emit the selected index', () async {
      expectLater(cubit.stream, emits(2));

      cubit.selectTab(2);
    });

    test('selectTab should emit multiple selected indexes', () async {
      expectLater(cubit.stream, emitsInOrder([1, 3, 0]));

      cubit.selectTab(1);
      cubit.selectTab(3);
      cubit.selectTab(0);
    });
  });
}
