import 'package:flutter_test/flutter_test.dart';
import 'package:movixapp/features/onboarding/cubit/onboarding_cubit.dart';
import 'package:movixapp/features/onboarding/data/onboarding_data.dart';

void main() {
  group('OnboardingCubit', () {
    late OnboardingCubit cubit;

    setUp(() {
      cubit = OnboardingCubit();
    });

    tearDown(() {
      if (!cubit.isClosed) {
        cubit.close();
      }
    });

    test('initial state has currentPage 0 and preset data', () {
      expect(cubit.state.currentPage, 0);
      expect(cubit.state.data, OnboardingData.preset);
      expect(cubit.isLastPage, isFalse);
    });

    test('pageChanged emits state with updated page index', () {
      cubit.pageChanged(1);
      expect(cubit.state.currentPage, 1);
      expect(cubit.isLastPage, isFalse);

      cubit.pageChanged(3);
      expect(cubit.state.currentPage, 3);
      expect(cubit.isLastPage, isTrue);
    });

    test('pageChanged does not emit when page is unchanged', () async {
      expectLater(cubit.stream, neverEmits(anything));
      cubit.pageChanged(0);
      await cubit.close();
    });
  });
}
