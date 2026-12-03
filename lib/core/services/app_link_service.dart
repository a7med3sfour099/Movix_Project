import 'package:app_links/app_links.dart';
import 'package:flutter/material.dart';

class AppLinkService {
  final AppLinks _appLinks = AppLinks();

  Future<void> init({
    required void Function(String oobCode) onPasswordResetLink,
    required void Function(String oobCode) onEmailVerificationLink,
  }) async {
    // The initial link that opened the app from a terminated state.
    final initialUri = await _appLinks.getInitialLink();
    if (initialUri != null) {
      _handleUri(initialUri, onPasswordResetLink, onEmailVerificationLink);
    }

    // The app link stream emits links received while the app is already running.
    _appLinks.uriLinkStream.listen((uri) {
      _handleUri(uri, onPasswordResetLink, onEmailVerificationLink);
    });
  }

  void _handleUri(
    Uri uri,
    void Function(String oobCode) onPasswordResetLink,
    void Function(String oobCode) onEmailVerificationLink,
  ) {
    // Firebase or custom links may wrap the actual action URL inside the "link" parameter.
    final nestedLink = uri.queryParameters['link'];
    final actionUri = nestedLink != null ? Uri.tryParse(nestedLink) : uri;

    final targetUri = actionUri ?? uri;

    final mode =
        targetUri.queryParameters['mode'] ?? uri.queryParameters['mode'];
    final oobCode =
        targetUri.queryParameters['oobCode'] ?? uri.queryParameters['oobCode'];

    debugPrint('Action mode: $mode');
    debugPrint('Has oobCode: ${oobCode != null && oobCode.isNotEmpty}');

    final code = oobCode;

    if (code == null || code.isEmpty) {
      debugPrint('Invalid Firebase action link: missing oobCode');
      return;
    }

    switch (mode) {
      case 'resetPassword':
        onPasswordResetLink(code);
        break;

      case 'verifyEmail':
        onEmailVerificationLink(code);
        break;

      default:
        debugPrint('Unsupported Firebase action mode: $mode');
    }
  }
}
