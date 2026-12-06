import 'package:flutter/widgets.dart';
import 'package:movixapp/core/network/firebase_error_handler.dart';
import 'package:movixapp/l10n/app_localizations.dart';

class AuthErrorLocalizer {
  static String getMessage(BuildContext context, AuthError error) {
    final l10n = AppLocalizations.of(context)!;

    switch (error) {
      case AuthError.emailAlreadyInUse:
        return l10n.authEmailAlreadyInUse;

      case AuthError.invalidEmail:
        return l10n.authInvalidEmail;

      case AuthError.noCurrentUser:
        return l10n.authNoCurrentUser;

      case AuthError.weakPassword:
        return l10n.authWeakPassword;

      case AuthError.operationNotAllowed:
        return l10n.authOperationNotAllowed;

      case AuthError.userNotFound:
        return l10n.authUserNotFound;

      case AuthError.invalidCredential:
        return l10n.authInvalidCredential;

      case AuthError.userDisabled:
        return l10n.authUserDisabled;

      case AuthError.networkRequestFailed:
        return l10n.authNetworkError;

      case AuthError.tooManyRequests:
        return l10n.authTooManyRequests;

      case AuthError.requiresRecentLogin:
        return l10n.authRequiresRecentLogin;

      case AuthError.credentialAlreadyInUse:
        return l10n.authCredentialAlreadyInUse;

      case AuthError.emailNotVerified:
        return l10n.authEmailNotVerified;

      case AuthError.unknown:
        return l10n.authUnknownError;
    }
  }
}
