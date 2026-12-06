import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:movixapp/core/network/firebase_error_handler.dart';
import 'package:movixapp/core/services/auth_service.dart';
import 'package:movixapp/features/auth/cubit/change_password_cubit.dart';
import 'package:movixapp/features/auth/cubit/change_password_state.dart';

class MockAuthService extends Mock implements AuthService {}

class MockUser extends Mock implements User {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late ChangePasswordCubit cubit;
  late MockAuthService mockAuthService;
  late MockUser mockUser;

  const currentPassword = 'OldPassword123!';
  const newPassword = 'NewPassword123!';
  const email = 'test@example.com';

  setUp(() {
    mockAuthService = MockAuthService();
    mockUser = MockUser();

    cubit = ChangePasswordCubit(service: mockAuthService);
  });

  tearDown(() async {
    await cubit.close();
  });

  group('ChangePasswordCubit', () {
    test('initial state should be ChangePasswordInitial', () {
      expect(cubit.state, isA<ChangePasswordInitial>());
    });

    test('should emit Failure when no user is logged in', () async {
      when(() => mockAuthService.currentUser).thenReturn(null);

      final expectation = expectLater(
        cubit.stream,
        emitsInOrder([
          isA<ChangePasswordLoading>(),
          isA<ChangePasswordFailure>(),
        ]),
      );

      await cubit.changePassword(
        currentPassword: currentPassword,
        newPassword: newPassword,
      );

      await expectation;

      expect(
        (cubit.state as ChangePasswordFailure).message,
        AuthError.noCurrentUser,
      );
    });

    test('should emit Failure when user has no email', () async {
      when(() => mockAuthService.currentUser).thenReturn(mockUser);
      when(() => mockUser.email).thenReturn(null);

      final expectation = expectLater(
        cubit.stream,
        emitsInOrder([
          isA<ChangePasswordLoading>(),
          isA<ChangePasswordFailure>(),
        ]),
      );

      await cubit.changePassword(
        currentPassword: currentPassword,
        newPassword: newPassword,
      );

      await expectation;
    });

    test('should emit Loading then Success when password changes', () async {
      when(() => mockAuthService.currentUser).thenReturn(mockUser);
      when(() => mockUser.email).thenReturn(email);

      when(
        () => mockAuthService.changePassword(
          email: email,
          currentPassword: currentPassword,
          newPassword: newPassword,
        ),
      ).thenAnswer((_) async {});

      final expectation = expectLater(
        cubit.stream,
        emitsInOrder([
          isA<ChangePasswordLoading>(),
          isA<ChangePasswordSuccess>(),
        ]),
      );

      await cubit.changePassword(
        currentPassword: currentPassword,
        newPassword: newPassword,
      );

      await expectation;

      verify(
        () => mockAuthService.changePassword(
          email: email,
          currentPassword: currentPassword,
          newPassword: newPassword,
        ),
      ).called(1);
    });

    test('should emit Failure when service throws an exception', () async {
      when(() => mockAuthService.currentUser).thenReturn(mockUser);
      when(() => mockUser.email).thenReturn(email);

      when(
        () => mockAuthService.changePassword(
          email: any(named: 'email'),
          currentPassword: any(named: 'currentPassword'),
          newPassword: any(named: 'newPassword'),
        ),
      ).thenThrow(Exception('Network error'));

      final expectation = expectLater(
        cubit.stream,
        emitsInOrder([
          isA<ChangePasswordLoading>(),
          isA<ChangePasswordFailure>(),
        ]),
      );

      await cubit.changePassword(
        currentPassword: currentPassword,
        newPassword: newPassword,
      );

      await expectation;

      expect((cubit.state as ChangePasswordFailure).message, AuthError.unknown);
    });

    test('should emit ChangePasswordTyping when password changes', () async {
      final expectation = expectLater(
        cubit.stream,
        emits(isA<ChangePasswordTyping>()),
      );

      cubit.onPasswordChanged();

      await expectation;
    });

    test('should clear all password controllers', () {
      cubit.currentPasswordController.text = currentPassword;
      cubit.newPasswordController.text = newPassword;
      cubit.confirmPasswordController.text = newPassword;

      cubit.clearControllers();

      expect(cubit.currentPasswordController.text, isEmpty);
      expect(cubit.newPasswordController.text, isEmpty);
      expect(cubit.confirmPasswordController.text, isEmpty);
    });
  });
}
