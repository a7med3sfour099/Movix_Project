import 'dart:async';
import 'dart:convert';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:movixapp/core/routes/nav_key.dart';
import 'package:movixapp/core/services/auth_service.dart';
import 'package:movixapp/features/details/views/media_details_view.dart';

class AppNavigationService {
  AppNavigationService._();

  static final AppNavigationService instance = AppNavigationService._();

  GlobalKey<NavigatorState> get navigatorKey => NavKey.navigatorKey;

  // Password reset
  String? _pendingOobCode;
  bool get hasPendingPasswordResetLink => _pendingOobCode != null;
  String? _lastHandledOobCode;
  bool _isVerifying = false;

  // Email verification
  String? _pendingVerificationOobCode;
  String? _lastHandledVerificationOobCode;
  bool _isVerifyingEmail = false;

  bool get hasPendingEmailVerificationLink =>
      _pendingVerificationOobCode != null;

  // Notifications
  Map<String, dynamic>? _pendingMedia;
  bool _isNavigatingToPendingMedia = false;

  /// Handles pending notification payload.
  void handleNotificationPayload(String? payload) {
    if (payload == null || payload.isEmpty) return;

    try {
      final data = jsonDecode(payload);

      if (data is! Map<String, dynamic>) return;

      final mediaId = data['mediaId'];
      final mediaType = data['mediaType'];

      if (mediaId is! int || (mediaType != 'movie' && mediaType != 'tv')) {
        return;
      }

      _pendingMedia = {'mediaId': mediaId, 'mediaType': mediaType};

      handlePendingNotificationNavigation();
    } catch (e) {
      debugPrint('Invalid notification payload: $e');
    }
  }

  /// Handles pending notification navigation.
  void handlePendingNotificationNavigation() {
    unawaited(_navigateToPendingMedia());
  }

  Future<void> _navigateToPendingMedia() async {
    if (_isNavigatingToPendingMedia) return;

    final media = _pendingMedia;
    if (media == null) return;

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    _isNavigatingToPendingMedia = true;

    try {
      final canAccess = await authService.value.canAccessApp(user);

      if (!canAccess) return;

      // Ensure the same user is still signed in.
      if (FirebaseAuth.instance.currentUser?.uid != user.uid) {
        return;
      }

      final navigator = navigatorKey.currentState;
      if (navigator == null) return;

      _pendingMedia = null;

      navigator.push(
        MaterialPageRoute(
          builder: (_) => MediaDetailsView(
            id: media['mediaId'] as int,
            type: media['mediaType'] as String,
          ),
        ),
      );
    } catch (e) {
      debugPrint('Notification navigation failed: $e');
    } finally {
      _isNavigatingToPendingMedia = false;
    }
  }

  /// Handles email verification links.
  Future<void> handleEmailVerificationLink(String oobCode) async {
    if (_isVerifyingEmail || oobCode == _lastHandledVerificationOobCode) {
      return;
    }

    final navigator = navigatorKey.currentState;

    if (navigator == null) {
      _pendingVerificationOobCode = oobCode;
      return;
    }

    _isVerifyingEmail = true;
    _lastHandledVerificationOobCode = oobCode;

    try {
      await FirebaseAuth.instance.applyActionCode(oobCode);
      await FirebaseAuth.instance.currentUser?.reload();

      _pendingVerificationOobCode = null;

      navigator.pushNamedAndRemoveUntil('/email-verified', (route) => false);

      debugPrint('Email verification completed successfully');
    } on FirebaseAuthException catch (e) {
      _pendingVerificationOobCode = null;
      _lastHandledVerificationOobCode = null;

      debugPrint('Email verification failed: ${e.code} - ${e.message}');

      navigatorKey.currentState?.pushNamedAndRemoveUntil(
        '/email-verification-error',
        (route) => false,
      );
    } catch (e) {
      _pendingVerificationOobCode = null;
      _lastHandledVerificationOobCode = null;

      debugPrint('Unexpected email verification error: $e');
    } finally {
      _isVerifyingEmail = false;
    }
  }

  /// Handles pending email verification links when the app is in the background.
  Future<void> handlePendingEmailVerificationLink() async {
    final oobCode = _pendingVerificationOobCode;

    if (oobCode == null) return;

    if (navigatorKey.currentState == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        handlePendingEmailVerificationLink();
      });
      return;
    }

    _pendingVerificationOobCode = null;
    await handleEmailVerificationLink(oobCode);
  }

  /// Handles password reset links.
  Future<void> handlePasswordResetLink(String oobCode) async {
    final navigator = navigatorKey.currentState;

    if (_isVerifying || oobCode == _lastHandledOobCode) return;

    if (navigator == null) {
      _pendingOobCode = oobCode;
      return;
    }

    _isVerifying = true;
    _lastHandledOobCode = oobCode;

    try {
      final email = await FirebaseAuth.instance.verifyPasswordResetCode(
        oobCode,
      );

      debugPrint('Password reset code is valid for email: $email');
      _lastHandledOobCode = oobCode;
    } on FirebaseAuthException catch (e) {
      _pendingOobCode = null;
      _isVerifying = false;

      navigator.pushNamedAndRemoveUntil('/login', (route) => false);

      debugPrint('Error verifying password reset code: ${e.message}');
      return;
    } catch (e) {
      _pendingOobCode = null;
      _isVerifying = false;

      debugPrint('Error verifying password reset code: $e');
      return;
    }

    _pendingOobCode = null;
    _isVerifying = false;

    navigator.pushNamed('/reset-password', arguments: oobCode);
  }

  Future<void> handlePendingPasswordResetLink() async {
    final oobCode = _pendingOobCode;

    if (oobCode == null) return;

    if (navigatorKey.currentState == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        handlePendingPasswordResetLink();
      });
      return;
    }

    _pendingOobCode = null;
    await handlePasswordResetLink(oobCode);
  }

  Future<void> clearPasswordResetLink() async {
    _pendingOobCode = null;
  }
}
