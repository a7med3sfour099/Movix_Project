import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:movixapp/core/services/auth_service.dart';

class MockFirebaseAuth extends Mock implements FirebaseAuth {}

class MockUser extends Mock implements User {}

class MockUserCredential extends Mock implements UserCredential {}

class MockUserInfo extends Mock implements UserInfo {}

class MockIdTokenResult extends Mock implements IdTokenResult {}

class MockAuthCredential extends Mock implements AuthCredential {}

class MockAuthProvider extends Mock implements AuthProvider {}

class FakeAuthCredential extends Fake implements AuthCredential {}

class FakeAuthProvider extends Fake implements AuthProvider {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late MockFirebaseAuth mockFirebaseAuth;
  late AuthService authService;

  const email = 'test@example.com';
  const password = 'Password123!';
  const newPassword = 'NewPassword123!';

  setUpAll(() {
    registerFallbackValue(FakeAuthCredential());
    registerFallbackValue(FakeAuthProvider());
  });

  setUp(() {
    mockFirebaseAuth = MockFirebaseAuth();
    authService = AuthService(firebaseAuth: mockFirebaseAuth);
  });

  group('AuthService - Constructor and Getters', () {
    test('should use the injected FirebaseAuth instance', () {
      expect(authService.firebaseAuth, mockFirebaseAuth);
    });

    test('currentUser should return the current Firebase user', () {
      final user = MockUser();

      when(() => mockFirebaseAuth.currentUser).thenReturn(user);

      expect(authService.currentUser, user);
    });

    test('currentUser should return null when no user is signed in', () {
      when(() => mockFirebaseAuth.currentUser).thenReturn(null);

      expect(authService.currentUser, isNull);
    });

    test('isGuest should return true for anonymous users', () {
      final user = MockUser();

      when(() => mockFirebaseAuth.currentUser).thenReturn(user);
      when(() => user.isAnonymous).thenReturn(true);

      expect(authService.isGuest, isTrue);
    });

    test('isGuest should return false when user is not anonymous', () {
      final user = MockUser();

      when(() => mockFirebaseAuth.currentUser).thenReturn(user);
      when(() => user.isAnonymous).thenReturn(false);

      expect(authService.isGuest, isFalse);
    });

    test('isGuest should return false when no user is signed in', () {
      when(() => mockFirebaseAuth.currentUser).thenReturn(null);

      expect(authService.isGuest, isFalse);
    });

    test(
      'hasPasswordProvider should return true when password provider exists',
      () {
        final user = MockUser();
        final userInfo = MockUserInfo();

        when(() => mockFirebaseAuth.currentUser).thenReturn(user);
        when(() => user.providerData).thenReturn([userInfo]);
        when(() => userInfo.providerId).thenReturn('password');

        expect(authService.hasPasswordProvider, isTrue);
      },
    );

    test(
      'hasPasswordProvider should return false without password provider',
      () {
        final user = MockUser();
        final userInfo = MockUserInfo();

        when(() => mockFirebaseAuth.currentUser).thenReturn(user);
        when(() => user.providerData).thenReturn([userInfo]);
        when(() => userInfo.providerId).thenReturn('google.com');

        expect(authService.hasPasswordProvider, isFalse);
      },
    );

    test('hasPasswordProvider should return false when no user exists', () {
      when(() => mockFirebaseAuth.currentUser).thenReturn(null);

      expect(authService.hasPasswordProvider, isFalse);
    });
  });

  group('AuthService - signedInWithPassword', () {
    test('should return false when no user exists', () async {
      when(() => mockFirebaseAuth.currentUser).thenReturn(null);

      expect(await authService.signedInWithPassword, isFalse);
    });

    test('should return true when sign in provider is password', () async {
      final user = MockUser();
      final tokenResult = MockIdTokenResult();

      when(() => mockFirebaseAuth.currentUser).thenReturn(user);
      when(() => user.getIdTokenResult()).thenAnswer((_) async => tokenResult);
      when(() => tokenResult.claims).thenReturn({
        'firebase': {'sign_in_provider': 'password'},
      });

      expect(await authService.signedInWithPassword, isTrue);
    });

    test('should return false when sign in provider is Google', () async {
      final user = MockUser();
      final tokenResult = MockIdTokenResult();

      when(() => mockFirebaseAuth.currentUser).thenReturn(user);
      when(() => user.getIdTokenResult()).thenAnswer((_) async => tokenResult);
      when(() => tokenResult.claims).thenReturn({
        'firebase': {'sign_in_provider': 'google.com'},
      });

      expect(await authService.signedInWithPassword, isFalse);
    });

    test('should return false when firebase claims are missing', () async {
      final user = MockUser();
      final tokenResult = MockIdTokenResult();

      when(() => mockFirebaseAuth.currentUser).thenReturn(user);
      when(() => user.getIdTokenResult()).thenAnswer((_) async => tokenResult);
      when(() => tokenResult.claims).thenReturn({});

      expect(await authService.signedInWithPassword, isFalse);
    });
  });

  group('AuthService - App Access Policy', () {
    Future<void> mockUserSession({
      required bool isAnonymous,
      required bool emailVerified,
      Map<String, dynamic>? claims,
    }) async {
      final user = MockUser();

      when(() => mockFirebaseAuth.currentUser).thenReturn(user);
      when(() => user.isAnonymous).thenReturn(isAnonymous);
      when(() => user.emailVerified).thenReturn(emailVerified);

      if (claims != null) {
        final tokenResult = MockIdTokenResult();

        when(
          () => user.getIdTokenResult(),
        ).thenAnswer((_) async => tokenResult);

        when(() => tokenResult.claims).thenReturn(claims);
      }
    }

    test('should allow anonymous users', () async {
      await mockUserSession(isAnonymous: true, emailVerified: false);

      final user = authService.currentUser!;

      expect(await authService.canAccessApp(user), isTrue);
    });

    test('should allow verified email/password users', () async {
      await mockUserSession(isAnonymous: false, emailVerified: true);

      final user = authService.currentUser!;

      expect(await authService.canAccessApp(user), isTrue);
    });

    test('should reject unverified email/password users', () async {
      await mockUserSession(
        isAnonymous: false,
        emailVerified: false,
        claims: {
          'firebase': {'sign_in_provider': 'password'},
        },
      );

      final user = authService.currentUser!;

      expect(await authService.canAccessApp(user), isFalse);
    });

    test('should allow Google sessions', () async {
      await mockUserSession(
        isAnonymous: false,
        emailVerified: false,
        claims: {
          'firebase': {'sign_in_provider': 'google.com'},
        },
      );

      final user = authService.currentUser!;

      expect(await authService.canAccessApp(user), isTrue);
    });

    test('should allow Facebook sessions', () async {
      await mockUserSession(
        isAnonymous: false,
        emailVerified: false,
        claims: {
          'firebase': {'sign_in_provider': 'facebook.com'},
        },
      );

      final user = authService.currentUser!;

      expect(await authService.canAccessApp(user), isTrue);
    });

    test('should allow Twitter sessions', () async {
      await mockUserSession(
        isAnonymous: false,
        emailVerified: false,
        claims: {
          'firebase': {'sign_in_provider': 'twitter.com'},
        },
      );

      final user = authService.currentUser!;

      expect(await authService.canAccessApp(user), isTrue);
    });

    test('should reject unknown providers', () async {
      await mockUserSession(
        isAnonymous: false,
        emailVerified: false,
        claims: {
          'firebase': {'sign_in_provider': 'unknown.provider'},
        },
      );

      final user = authService.currentUser!;

      expect(await authService.canAccessApp(user), isFalse);
    });

    test('should reject when Firebase claims are missing', () async {
      await mockUserSession(
        isAnonymous: false,
        emailVerified: false,
        claims: {},
      );

      final user = authService.currentUser!;

      expect(await authService.canAccessApp(user), isFalse);
    });
  });

  group('AuthService - Auth State', () {
    test('authStateChanges should return Firebase auth state stream', () {
      final stream = Stream<User?>.empty();

      when(() => mockFirebaseAuth.authStateChanges()).thenAnswer((_) => stream);

      expect(authService.authStateChanges, stream);
    });
  });

  group('AuthService - Email Authentication', () {
    test('signIn should call signInWithEmailAndPassword', () async {
      when(
        () => mockFirebaseAuth.signInWithEmailAndPassword(
          email: email,
          password: password,
        ),
      ).thenAnswer((_) async => MockUserCredential());

      await authService.signIn(email: email, password: password);

      verify(
        () => mockFirebaseAuth.signInWithEmailAndPassword(
          email: email,
          password: password,
        ),
      ).called(1);
    });

    test('signUp should call createUserWithEmailAndPassword', () async {
      when(
        () => mockFirebaseAuth.createUserWithEmailAndPassword(
          email: email,
          password: password,
        ),
      ).thenAnswer((_) async => MockUserCredential());

      await authService.signUp(email: email, password: password);

      verify(
        () => mockFirebaseAuth.createUserWithEmailAndPassword(
          email: email,
          password: password,
        ),
      ).called(1);
    });

    test('signInAsGuest should return Firebase user credential', () async {
      final credential = MockUserCredential();

      when(
        () => mockFirebaseAuth.signInAnonymously(),
      ).thenAnswer((_) async => credential);

      final result = await authService.signInAsGuest();

      expect(result, credential);
      verify(() => mockFirebaseAuth.signInAnonymously()).called(1);
    });

    test('signOut should call Firebase signOut', () async {
      when(() => mockFirebaseAuth.signOut()).thenAnswer((_) async {});

      await authService.signOut();

      verify(() => mockFirebaseAuth.signOut()).called(1);
    });
  });

  group('AuthService - Password Reset', () {
    test('should send password reset email with trimmed email', () async {
      when(
        () => mockFirebaseAuth.sendPasswordResetEmail(
          email: email,
          actionCodeSettings: any(named: 'actionCodeSettings'),
        ),
      ).thenAnswer((_) async {});

      await authService.sendPasswordResetEmail(email: '  $email  ');

      verify(
        () => mockFirebaseAuth.sendPasswordResetEmail(
          email: email,
          actionCodeSettings: any(named: 'actionCodeSettings'),
        ),
      ).called(1);
    });

    test('should confirm password reset', () async {
      when(
        () => mockFirebaseAuth.confirmPasswordReset(
          code: 'reset-code',
          newPassword: newPassword,
        ),
      ).thenAnswer((_) async {});

      await authService.confirmPasswordReset(
        oobCode: 'reset-code',
        newPassword: newPassword,
      );

      verify(
        () => mockFirebaseAuth.confirmPasswordReset(
          code: 'reset-code',
          newPassword: newPassword,
        ),
      ).called(1);
    });
  });

  group('AuthService - User Updates', () {
    test('should update username', () async {
      final user = MockUser();

      when(() => mockFirebaseAuth.currentUser).thenReturn(user);
      when(() => user.updateDisplayName('Test User')).thenAnswer((_) async {});

      await authService.updateUserName(userName: 'Test User');

      verify(() => user.updateDisplayName('Test User')).called(1);
    });

    test('should update photo URL', () async {
      final user = MockUser();

      when(() => mockFirebaseAuth.currentUser).thenReturn(user);
      when(
        () => user.updatePhotoURL('https://example.com/photo.jpg'),
      ).thenAnswer((_) async {});

      await authService.updatePhotoUrl(
        photoUrl: 'https://example.com/photo.jpg',
      );

      verify(
        () => user.updatePhotoURL('https://example.com/photo.jpg'),
      ).called(1);
    });

    test(
      'should not throw when updating username without a current user',
      () async {
        when(() => mockFirebaseAuth.currentUser).thenReturn(null);

        await expectLater(
          authService.updateUserName(userName: 'Test User'),
          completes,
        );
      },
    );

    test(
      'should not throw when updating photo without a current user',
      () async {
        when(() => mockFirebaseAuth.currentUser).thenReturn(null);

        await expectLater(
          authService.updatePhotoUrl(photoUrl: 'https://example.com/photo.jpg'),
          completes,
        );
      },
    );
  });

  group('AuthService - Change Password', () {
    test('should reauthenticate and update password', () async {
      final user = MockUser();

      when(() => mockFirebaseAuth.currentUser).thenReturn(user);
      when(
        () => user.reauthenticateWithCredential(any()),
      ).thenAnswer((_) async => MockUserCredential());
      when(() => user.updatePassword(newPassword)).thenAnswer((_) async {});

      await authService.changePassword(
        email: email,
        currentPassword: password,
        newPassword: newPassword,
      );

      verify(() => user.reauthenticateWithCredential(any())).called(1);
      verify(() => user.updatePassword(newPassword)).called(1);
    });
  });

  group('AuthService - Account Deletion', () {
    test('should reauthenticate, delete account and sign out', () async {
      final user = MockUser();

      when(() => mockFirebaseAuth.currentUser).thenReturn(user);
      when(
        () => user.reauthenticateWithCredential(any()),
      ).thenAnswer((_) async => MockUserCredential());
      when(() => user.delete()).thenAnswer((_) async {});
      when(() => mockFirebaseAuth.signOut()).thenAnswer((_) async {});

      await authService.deleteAccount(email: email, password: password);

      verify(() => user.reauthenticateWithCredential(any())).called(1);
      verify(() => user.delete()).called(1);
      verify(() => mockFirebaseAuth.signOut()).called(1);
    });
  });

  group('AuthService - Twitter Authentication', () {
    test('should sign in with Twitter provider', () async {
      final credential = MockUserCredential();

      when(
        () => mockFirebaseAuth.signInWithProvider(any()),
      ).thenAnswer((_) async => credential);

      final result = await authService.signInWithTwitter();

      expect(result, credential);
      verify(() => mockFirebaseAuth.signInWithProvider(any())).called(1);
    });
  });
  group('AuthService - Email Verification', () {
    test('should throw when no user is currently signed in', () async {
      when(() => mockFirebaseAuth.currentUser).thenReturn(null);

      await expectLater(
        authService.sendEmailVerification(),
        throwsA(isA<Exception>()),
      );
    });

    test('should send email verification to current user', () async {
      final user = MockUser();

      when(() => mockFirebaseAuth.currentUser).thenReturn(user);
      when(() => user.sendEmailVerification(any())).thenAnswer((_) async {});

      await authService.sendEmailVerification();

      verify(() => user.sendEmailVerification(any())).called(1);
    });
  });
}
