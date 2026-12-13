import 'package:firebase_auth/firebase_auth.dart';

enum AuthError {
  emailAlreadyInUse,
  invalidEmail,
  weakPassword,
  operationNotAllowed,
  userNotFound,
  invalidCredential,
  userDisabled,
  networkRequestFailed,
  tooManyRequests,
  requiresRecentLogin,
  credentialAlreadyInUse,
  emailNotVerified,
  unknown,
  noCurrentUser,
}

class FirebaseErrorHandler {
  static AuthError getMessage(Object error) {
    if (error is FirebaseAuthException) {
      switch (error.code) {
        case 'email-already-in-use':
          return AuthError.emailAlreadyInUse;

        case 'invalid-email':
          return AuthError.invalidEmail;

        case 'weak-password':
          return AuthError.weakPassword;

        case 'operation-not-allowed':
          return AuthError.operationNotAllowed;

        case 'user-not-found':
          return AuthError.userNotFound;

        case 'wrong-password':
        case 'invalid-credential':
          return AuthError.invalidCredential;

        case 'user-disabled':
          return AuthError.userDisabled;

        case 'network-request-failed':
          return AuthError.networkRequestFailed;

        case 'too-many-requests':
          return AuthError.tooManyRequests;

        case 'requires-recent-login':
          return AuthError.requiresRecentLogin;

        case 'credential-already-in-use':
        case 'account-exists-with-different-credential':
          return AuthError.credentialAlreadyInUse;

        default:
          return AuthError.unknown;
      }
    }

    return AuthError.unknown;
  }
}
