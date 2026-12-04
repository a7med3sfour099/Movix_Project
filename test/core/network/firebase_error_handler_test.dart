import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:movixapp/core/network/firebase_error_handler.dart';

void main() {
  group('FirebaseErrorHandler', () {
    test('should return correct message for email-already-in-use', () {
      final error = FirebaseAuthException(code: 'email-already-in-use');

      expect(
        FirebaseErrorHandler.getMessage(error),
        'This email is already registered.',
      );
    });

    test('should return correct message for invalid-email', () {
      final error = FirebaseAuthException(code: 'invalid-email');

      expect(
        FirebaseErrorHandler.getMessage(error),
        'Please enter a valid email address.',
      );
    });

    test('should return correct message for weak-password', () {
      final error = FirebaseAuthException(code: 'weak-password');

      expect(
        FirebaseErrorHandler.getMessage(error),
        'Your password is too weak.',
      );
    });

    test('should return correct message for operation-not-allowed', () {
      final error = FirebaseAuthException(code: 'operation-not-allowed');

      expect(
        FirebaseErrorHandler.getMessage(error),
        'This authentication method is not enabled.',
      );
    });

    test('should return correct message for user-not-found', () {
      final error = FirebaseAuthException(code: 'user-not-found');

      expect(
        FirebaseErrorHandler.getMessage(error),
        'No account found with this email.',
      );
    });

    test(
      'should return same message for wrong-password and invalid-credential',
      () {
        final wrongPassword = FirebaseAuthException(code: 'wrong-password');
        final invalidCredential = FirebaseAuthException(
          code: 'invalid-credential',
        );

        expect(
          FirebaseErrorHandler.getMessage(wrongPassword),
          'Incorrect email or password.',
        );
        expect(
          FirebaseErrorHandler.getMessage(invalidCredential),
          'Incorrect email or password.',
        );
      },
    );

    test('should return correct message for user-disabled', () {
      final error = FirebaseAuthException(code: 'user-disabled');

      expect(
        FirebaseErrorHandler.getMessage(error),
        'This account has been disabled.',
      );
    });

    test('should return correct message for network-request-failed', () {
      final error = FirebaseAuthException(code: 'network-request-failed');

      expect(
        FirebaseErrorHandler.getMessage(error),
        'Check your internet connection and try again.',
      );
    });

    test('should return correct message for too-many-requests', () {
      final error = FirebaseAuthException(code: 'too-many-requests');

      expect(
        FirebaseErrorHandler.getMessage(error),
        'Too many attempts. Please try again later.',
      );
    });

    test('should return correct message for requires-recent-login', () {
      final error = FirebaseAuthException(code: 'requires-recent-login');

      expect(
        FirebaseErrorHandler.getMessage(error),
        'Please log in again to perform this action.',
      );
    });

    test('should return same message for linked credential errors', () {
      final credentialInUse = FirebaseAuthException(
        code: 'credential-already-in-use',
      );
      final differentCredential = FirebaseAuthException(
        code: 'account-exists-with-different-credential',
      );

      const expected = 'This credential is already linked to another account.';

      expect(FirebaseErrorHandler.getMessage(credentialInUse), expected);
      expect(FirebaseErrorHandler.getMessage(differentCredential), expected);
    });

    test('should return correct message for guest-user', () {
      final error = FirebaseAuthException(code: 'guest-user');

      expect(
        FirebaseErrorHandler.getMessage(error),
        'You are currently logged in as a guest. Please log in with your account to perform this action.',
      );
    });

    test('should return default authentication message for unknown code', () {
      final error = FirebaseAuthException(code: 'unknown-error');

      expect(
        FirebaseErrorHandler.getMessage(error),
        'Authentication failed. Please try again.',
      );
    });

    test('should return generic message for non FirebaseAuthException', () {
      final error = Exception('Unexpected error');

      expect(
        FirebaseErrorHandler.getMessage(error),
        'Something went wrong. Please try again.',
      );
    });
  });
}
