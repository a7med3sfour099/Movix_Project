import 'package:flutter_test/flutter_test.dart';
import 'package:movixapp/features/auth/cubit/password_visibility_cubit.dart';

void main() {
  group('PasswordVisibilityCubit', () {
    late PasswordVisibilityCubit cubit;

    tearDown(() async {
      await cubit.close();
    });

    test('initial state should be true by default', () {
      cubit = PasswordVisibilityCubit();

      expect(cubit.state, isTrue);
    });

    test('should use the provided initial value', () {
      cubit = PasswordVisibilityCubit(initialValue: false);

      expect(cubit.state, isFalse);
    });

    test('should toggle visibility from true to false', () {
      cubit = PasswordVisibilityCubit(initialValue: true);

      cubit.toggleVisibility();

      expect(cubit.state, isFalse);
    });

    test('should toggle visibility from false to true', () {
      cubit = PasswordVisibilityCubit(initialValue: false);

      cubit.toggleVisibility();

      expect(cubit.state, isTrue);
    });

    test('should toggle visibility multiple times', () {
      cubit = PasswordVisibilityCubit();

      cubit
        ..toggleVisibility()
        ..toggleVisibility()
        ..toggleVisibility();

      expect(cubit.state, isFalse);
    });
  });
}
