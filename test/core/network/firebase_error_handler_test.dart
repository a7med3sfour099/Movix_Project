import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:movixapp/core/network/firebase_error_handler.dart';

void main() {
  group('FirebaseErrorHandler', () {
    test('should return emailAlreadyInUse for email-already-in-use', () {
      final error = FirebaseAuthException(code: 'email-already-in-use');

      expect(
        FirebaseErrorHandler.getMessage(error),
        AuthError.emailAlreadyInUse,
      );
    });

    test('should return invalidEmail for invalid-email', () {
      final error = FirebaseAuthException(code: 'invalid-email');

      expect(FirebaseErrorHandler.getMessage(error), AuthError.invalidEmail);
    });

    test('should return weakPassword for weak-password', () {
      final error = FirebaseAuthException(code: 'weak-password');

      expect(FirebaseErrorHandler.getMessage(error), AuthError.weakPassword);
    });

    test('should return operationNotAllowed for operation-not-allowed', () {
      final error = FirebaseAuthException(code: 'operation-not-allowed');

      expect(
        FirebaseErrorHandler.getMessage(error),
        AuthError.operationNotAllowed,
      );
    });

    test('should return userNotFound for user-not-found', () {
      final error = FirebaseAuthException(code: 'user-not-found');

      expect(FirebaseErrorHandler.getMessage(error), AuthError.userNotFound);
    });

    test('should return invalidCredential for wrong-password', () {
      final error = FirebaseAuthException(code: 'wrong-password');

      expect(
        FirebaseErrorHandler.getMessage(error),
        AuthError.invalidCredential,
      );
    });

    test('should return invalidCredential for invalid-credential', () {
      final error = FirebaseAuthException(code: 'invalid-credential');

      expect(
        FirebaseErrorHandler.getMessage(error),
        AuthError.invalidCredential,
      );
    });

    test('should return userDisabled for user-disabled', () {
      final error = FirebaseAuthException(code: 'user-disabled');

      expect(FirebaseErrorHandler.getMessage(error), AuthError.userDisabled);
    });

    test('should return networkRequestFailed for network-request-failed', () {
      final error = FirebaseAuthException(code: 'network-request-failed');

      expect(
        FirebaseErrorHandler.getMessage(error),
        AuthError.networkRequestFailed,
      );
    });

    test('should return tooManyRequests for too-many-requests', () {
      final error = FirebaseAuthException(code: 'too-many-requests');

      expect(FirebaseErrorHandler.getMessage(error), AuthError.tooManyRequests);
    });

    test('should return requiresRecentLogin for requires-recent-login', () {
      final error = FirebaseAuthException(code: 'requires-recent-login');

      expect(
        FirebaseErrorHandler.getMessage(error),
        AuthError.requiresRecentLogin,
      );
    });

    test(
      'should return credentialAlreadyInUse for linked credential errors',
      () {
        final credentialInUse = FirebaseAuthException(
          code: 'credential-already-in-use',
        );
        final differentCredential = FirebaseAuthException(
          code: 'account-exists-with-different-credential',
        );

        expect(
          FirebaseErrorHandler.getMessage(credentialInUse),
          AuthError.credentialAlreadyInUse,
        );
        expect(
          FirebaseErrorHandler.getMessage(differentCredential),
          AuthError.credentialAlreadyInUse,
        );
      },
    );

    test('should return unknown for guest-user', () {
      final error = FirebaseAuthException(code: 'guest-user');

      expect(FirebaseErrorHandler.getMessage(error), AuthError.unknown);
    });

    test('should return unknown for an unsupported Firebase error code', () {
      final error = FirebaseAuthException(code: 'unknown-error');

      expect(FirebaseErrorHandler.getMessage(error), AuthError.unknown);
    });

    test('should return unknown for non FirebaseAuthException', () {
      final error = Exception('Unexpected error');

      expect(FirebaseErrorHandler.getMessage(error), AuthError.unknown);
    });
  });
}
