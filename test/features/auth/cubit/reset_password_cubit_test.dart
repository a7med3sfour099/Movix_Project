import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:movixapp/core/network/firebase_error_handler.dart';
import 'package:movixapp/core/services/auth_service.dart';
import 'package:movixapp/features/auth/cubit/reset_password_cubit.dart';
import 'package:movixapp/features/auth/cubit/forget_password_state.dart';

class MockAuthService extends Mock implements AuthService {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late ResetPasswordCubit cubit;
  late MockAuthService mockAuthService;

  const testCode = 'test-oob-code';
  const testPassword = 'NewPassword123!';

  setUp(() {
    mockAuthService = MockAuthService();

    cubit = ResetPasswordCubit(oobCode: testCode, service: mockAuthService);
  });

  tearDown(() async {
    await cubit.close();
  });

  group('ResetPasswordCubit', () {
    test('initial state should be ForgetPasswordInitial', () {
      expect(cubit.state, isA<ForgetPasswordInitial>());
    });

    test('should emit Loading then Success when reset succeeds', () async {
      when(
        () => mockAuthService.confirmPasswordReset(
          oobCode: any(named: 'oobCode'),
          newPassword: any(named: 'newPassword'),
        ),
      ).thenAnswer((_) async {});

      final expectation = expectLater(
        cubit.stream,
        emitsInOrder([
          isA<ResetPasswordLoading>(),
          isA<ResetPasswordSuccess>(),
        ]),
      );

      await cubit.resetPassword(newPassword: testPassword);
      await expectation;

      verify(
        () => mockAuthService.confirmPasswordReset(
          oobCode: testCode,
          newPassword: testPassword,
        ),
      ).called(1);
    });

    test('should emit Failure with unknown error when reset throws', () async {
      when(
        () => mockAuthService.confirmPasswordReset(
          oobCode: any(named: 'oobCode'),
          newPassword: any(named: 'newPassword'),
        ),
      ).thenThrow(Exception('Reset failed'));

      final expectation = expectLater(
        cubit.stream,
        emitsInOrder([
          isA<ResetPasswordLoading>(),
          isA<ResetPasswordFailure>(),
        ]),
      );

      await cubit.resetPassword(newPassword: testPassword);
      await expectation;

      expect(cubit.state, isA<ResetPasswordFailure>());
      expect((cubit.state as ResetPasswordFailure).message, AuthError.unknown);
    });

    test('should emit ResetPasswordTyping when password changes', () async {
      final expectation = expectLater(
        cubit.stream,
        emits(isA<ResetPasswordTyping>()),
      );

      cubit.onPasswordChanged();

      await expectation;
    });

    test('should clear password controllers', () {
      cubit.newPasswordController.text = testPassword;
      cubit.confirmPasswordController.text = testPassword;

      cubit.clearControllers();

      expect(cubit.newPasswordController.text, isEmpty);
      expect(cubit.confirmPasswordController.text, isEmpty);
    });
  });
}
