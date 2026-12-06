import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:movixapp/core/network/firebase_error_handler.dart';
import 'package:movixapp/core/services/auth_service.dart';
import 'package:movixapp/features/auth/cubit/auth_cubit.dart';
import 'package:movixapp/features/auth/cubit/auth_state.dart';

class MockAuthService extends Mock implements AuthService {}

class MockUser extends Mock implements User {}

class MockUserCredential extends Mock implements UserCredential {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AuthCubit cubit;
  late MockAuthService mockAuthService;
  late MockUser mockUser;

  const email = 'test@example.com';
  const password = 'Password123!';
  const userName = 'Test User';

  setUp(() {
    mockAuthService = MockAuthService();
    mockUser = MockUser();

    cubit = AuthCubit(service: mockAuthService);
  });

  tearDown(() async {
    await cubit.close();
  });

  group('AuthCubit', () {
    test('initial state should be AuthInitial', () {
      expect(cubit.state, isA<AuthInitial>());
    });

    test(
      'should emit AuthPasswordChanged when password fields update',
      () async {
        final expectation = expectLater(
          cubit.stream,
          emits(isA<AuthPasswordChanged>()),
        );

        cubit.updatePasswordFields(
          password: password,
          confirmPassword: password,
        );

        await expectation;

        final state = cubit.state as AuthPasswordChanged;

        expect(state.password, password);
        expect(state.confirmPassword, password);
      },
    );

    test('should clear all controllers', () {
      cubit.nameController.text = userName;
      cubit.signupEmailController.text = email;
      cubit.loginEmailController.text = email;
      cubit.passwordController.text = password;
      cubit.confirmPasswordController.text = password;

      cubit.clearControllers();

      expect(cubit.nameController.text, isEmpty);
      expect(cubit.signupEmailController.text, isEmpty);
      expect(cubit.loginEmailController.text, isEmpty);
      expect(cubit.passwordController.text, isEmpty);
      expect(cubit.confirmPasswordController.text, isEmpty);
    });

    test('should preserve login email when clearLoginEmail is false', () {
      cubit.nameController.text = userName;
      cubit.signupEmailController.text = email;
      cubit.loginEmailController.text = email;

      cubit.clearControllers(clearLoginEmail: false);

      expect(cubit.nameController.text, isEmpty);
      expect(cubit.signupEmailController.text, isEmpty);
      expect(cubit.loginEmailController.text, email);
    });

    test(
      'should emit Loading then SignupSuccess when signup succeeds',
      () async {
        when(
          () => mockAuthService.signUp(
            email: any(named: 'email'),
            password: any(named: 'password'),
          ),
        ).thenAnswer((_) async {});

        when(
          () => mockAuthService.sendEmailVerification(),
        ).thenAnswer((_) async {});

        when(
          () =>
              mockAuthService.updateUserName(userName: any(named: 'userName')),
        ).thenAnswer((_) async {});

        when(() => mockAuthService.signOut()).thenAnswer((_) async {});

        final expectation = expectLater(
          cubit.stream,
          emitsInOrder([isA<AuthLoading>(), isA<AuthSignupSuccess>()]),
        );

        await cubit.signUp(
          email: ' test@example.com ',
          password: password,
          userName: ' Test User ',
        );

        await expectation;

        verify(
          () => mockAuthService.signUp(email: email, password: password),
        ).called(1);

        verify(() => mockAuthService.sendEmailVerification()).called(1);

        verify(
          () => mockAuthService.updateUserName(userName: userName),
        ).called(1);

        verify(() => mockAuthService.signOut()).called(1);
      },
    );

    test('should skip username update when username is empty', () async {
      when(
        () => mockAuthService.signUp(
          email: any(named: 'email'),
          password: any(named: 'password'),
        ),
      ).thenAnswer((_) async {});

      when(
        () => mockAuthService.sendEmailVerification(),
      ).thenAnswer((_) async {});

      when(() => mockAuthService.signOut()).thenAnswer((_) async {});

      await cubit.signUp(email: email, password: password, userName: '  ');

      verifyNever(
        () => mockAuthService.updateUserName(userName: any(named: 'userName')),
      );

      expect(cubit.state, isA<AuthSignupSuccess>());
    });

    test('should emit AuthFailure when signup fails', () async {
      when(
        () => mockAuthService.signUp(
          email: any(named: 'email'),
          password: any(named: 'password'),
        ),
      ).thenThrow(Exception('Signup failed'));

      final expectation = expectLater(
        cubit.stream,
        emitsInOrder([isA<AuthLoading>(), isA<AuthFailure>()]),
      );

      await cubit.signUp(email: email, password: password);
      await expectation;

      expect((cubit.state as AuthFailure).message, AuthError.unknown);
    });

    test('should emit LoginSuccess when email is verified', () async {
      when(
        () => mockAuthService.signIn(email: email, password: password),
      ).thenAnswer((_) async {});

      when(() => mockAuthService.currentUser).thenReturn(mockUser);
      when(() => mockUser.emailVerified).thenReturn(true);

      final expectation = expectLater(
        cubit.stream,
        emitsInOrder([isA<AuthLoading>(), isA<AuthLoginSuccess>()]),
      );

      await cubit.login(email: email, password: password);
      await expectation;

      verify(
        () => mockAuthService.signIn(email: email, password: password),
      ).called(1);
    });

    test('should reject login when email is not verified', () async {
      when(
        () => mockAuthService.signIn(email: email, password: password),
      ).thenAnswer((_) async {});

      when(() => mockAuthService.currentUser).thenReturn(mockUser);
      when(() => mockUser.emailVerified).thenReturn(false);
      when(() => mockAuthService.signOut()).thenAnswer((_) async {});

      final expectation = expectLater(
        cubit.stream,
        emitsInOrder([isA<AuthLoading>(), isA<AuthFailure>()]),
      );

      await cubit.login(email: email, password: password);
      await expectation;

      expect((cubit.state as AuthFailure).message, AuthError.emailNotVerified);

      verify(() => mockAuthService.signOut()).called(1);
    });

    test('should emit AuthFailure when login fails', () async {
      when(
        () => mockAuthService.signIn(email: email, password: password),
      ).thenThrow(Exception('Login failed'));

      final expectation = expectLater(
        cubit.stream,
        emitsInOrder([isA<AuthLoading>(), isA<AuthFailure>()]),
      );

      await cubit.login(email: email, password: password);
      await expectation;

      expect(cubit.state, isA<AuthFailure>());
    });

    test('should emit AuthInitial after successful logout', () async {
      when(() => mockAuthService.signOut()).thenAnswer((_) async {});

      final expectation = expectLater(
        cubit.stream,
        emitsInOrder([isA<AuthLoading>(), isA<AuthInitial>()]),
      );

      await cubit.logout();
      await expectation;

      verify(() => mockAuthService.signOut()).called(1);
    });

    test('should emit AuthFailure when logout fails', () async {
      when(
        () => mockAuthService.signOut(),
      ).thenThrow(Exception('Logout failed'));

      final expectation = expectLater(
        cubit.stream,
        emitsInOrder([isA<AuthLoading>(), isA<AuthFailure>()]),
      );

      await cubit.logout();
      await expectation;

      expect(cubit.state, isA<AuthFailure>());
    });

    test('should emit SocialLoginSuccess after Google login', () async {
      when(
        () => mockAuthService.signInWithGoogle(),
      ).thenAnswer((_) async => MockUserCredential());

      final expectation = expectLater(
        cubit.stream,
        emitsInOrder([isA<AuthLoading>(), isA<AuthSocialLoginSuccess>()]),
      );

      await cubit.loginWithGoogle();
      await expectation;
    });

    test('should emit SocialLoginSuccess after Facebook login', () async {
      when(
        () => mockAuthService.signInWithFacebook(),
      ).thenAnswer((_) async => MockUserCredential());

      final expectation = expectLater(
        cubit.stream,
        emitsInOrder([isA<AuthLoading>(), isA<AuthSocialLoginSuccess>()]),
      );

      await cubit.loginWithFacebook();
      await expectation;
    });

    test('should emit SocialLoginSuccess after Twitter login', () async {
      when(
        () => mockAuthService.signInWithTwitter(),
      ).thenAnswer((_) async => MockUserCredential());

      final expectation = expectLater(
        cubit.stream,
        emitsInOrder([isA<AuthLoading>(), isA<AuthSocialLoginSuccess>()]),
      );

      await cubit.loginWithTwitter();
      await expectation;
    });

    test('should emit AuthFailure when social login fails', () async {
      when(
        () => mockAuthService.signInWithGoogle(),
      ).thenThrow(Exception('Google login failed'));

      final expectation = expectLater(
        cubit.stream,
        emitsInOrder([isA<AuthLoading>(), isA<AuthFailure>()]),
      );

      await cubit.loginWithGoogle();
      await expectation;
    });

    test('should emit AuthGuest after successful guest login', () async {
      when(
        () => mockAuthService.signInAsGuest(),
      ).thenAnswer((_) async => MockUserCredential());

      final expectation = expectLater(
        cubit.stream,
        emitsInOrder([isA<AuthGuestLoading>(), isA<AuthGuest>()]),
      );

      await cubit.enterGuestMode();
      await expectation;
    });

    test('should emit AuthFailure when guest login fails', () async {
      when(
        () => mockAuthService.signInAsGuest(),
      ).thenThrow(Exception('Guest login failed'));

      final expectation = expectLater(
        cubit.stream,
        emitsInOrder([isA<AuthGuestLoading>(), isA<AuthFailure>()]),
      );

      await cubit.enterGuestMode();
      await expectation;
    });
  });
}
