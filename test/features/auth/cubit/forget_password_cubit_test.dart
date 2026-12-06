import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:movixapp/core/network/firebase_error_handler.dart';
import 'package:movixapp/core/services/auth_service.dart';
import 'package:movixapp/features/auth/cubit/forget_password_cubit.dart';
import 'package:movixapp/features/auth/cubit/forget_password_state.dart';

class MockAuthService extends Mock implements AuthService {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late ForgetPasswordCubit cubit;
  late MockAuthService mockAuthService;

  setUp(() {
    mockAuthService = MockAuthService();
    cubit = ForgetPasswordCubit(service: mockAuthService);
  });

  tearDown(() async {
    await cubit.close();
  });

  group('ForgetPasswordCubit', () {
    test('initial state should be ForgetPasswordInitial', () {
      expect(cubit.state, isA<ForgetPasswordInitial>());
    });

    test('should emit Loading then Success when request succeeds', () async {
      when(
        () =>
            mockAuthService.sendPasswordResetEmail(email: any(named: 'email')),
      ).thenAnswer((_) async {});

      cubit.emailController.text = 'test@example.com';

      final expectation = expectLater(
        cubit.stream,
        emitsInOrder([
          isA<ForgetPasswordLoading>(),
          isA<ForgetPasswordSuccess>(),
        ]),
      );

      await cubit.forgetPassword();
      await expectation;

      verify(
        () => mockAuthService.sendPasswordResetEmail(email: 'test@example.com'),
      ).called(1);
    });

    test(
      'should emit Failure with unknown error when request throws',
      () async {
        when(
          () => mockAuthService.sendPasswordResetEmail(
            email: any(named: 'email'),
          ),
        ).thenThrow(Exception('Network error'));

        final expectation = expectLater(
          cubit.stream,
          emitsInOrder([
            isA<ForgetPasswordLoading>(),
            isA<ForgetPasswordFailure>(),
          ]),
        );

        await cubit.forgetPassword();
        await expectation;

        expect(cubit.state, isA<ForgetPasswordFailure>());
        expect(
          (cubit.state as ForgetPasswordFailure).message,
          AuthError.unknown,
        );
      },
    );

    test('should clear email controller', () {
      cubit.emailController.text = 'test@example.com';

      cubit.clearControllers();

      expect(cubit.emailController.text, isEmpty);
    });

    test('should emit Loading then Success when request completes', () async {
      when(
        () =>
            mockAuthService.sendPasswordResetEmail(email: any(named: 'email')),
      ).thenAnswer((_) async {});

      final expectation = expectLater(
        cubit.stream,
        emitsInOrder([
          isA<ForgetPasswordLoading>(),
          isA<ForgetPasswordSuccess>(),
        ]),
      );

      await cubit.forgetPassword();
      await expectation;
    });
  });
}
