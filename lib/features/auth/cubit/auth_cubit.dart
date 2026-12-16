import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:movixapp/core/network/firebase_error_handler.dart';
import 'package:movixapp/core/services/auth_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  AuthCubit({AuthService? service})
    : _authService = service ?? authService.value,
      super(AuthInitial()) {
    unawaited(_restoreLoginEmail());
  }

  final AuthService _authService;

  static const String _savedLoginEmailKey = 'saved_login_email';

  final nameController = TextEditingController();
  final signupEmailController = TextEditingController();
  final loginEmailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  Future<void> _restoreLoginEmail() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedEmail = prefs.getString(_savedLoginEmailKey);

      if (!isClosed &&
          loginEmailController.text.isEmpty &&
          savedEmail != null) {
        loginEmailController.text = savedEmail;
      }
    } catch (error) {
      debugPrint('Failed to restore login email: $error');
    }
  }

  Future<void> _saveLoginEmail(String email) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_savedLoginEmailKey, email.trim());
    } catch (error) {
      debugPrint('Failed to save login email: $error');
    }
  }

  Future<void> _clearSavedLoginEmail() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_savedLoginEmailKey);
    } catch (error) {
      debugPrint('Failed to clear saved login email: $error');
    }
  }

  @override
  Future<void> close() {
    nameController.dispose();
    signupEmailController.dispose();
    loginEmailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();

    return super.close();
  }

  // Clear all controllers
  void clearControllers({bool clearLoginEmail = true}) {
    nameController.clear();
    signupEmailController.clear();

    if (clearLoginEmail) {
      loginEmailController.clear();
    }

    passwordController.clear();
    confirmPasswordController.clear();
  }

  // Update password fields
  void updatePasswordFields({
    required String password,
    required String confirmPassword,
  }) {
    emit(
      AuthPasswordChanged(password: password, confirmPassword: confirmPassword),
    );
  }

  // Sign up
  Future<void> signUp({
    required String email,
    required String password,
    String? userName,
  }) async {
    emit(AuthLoading(AuthMethod.email));

    var accountCreated = false;
    Object? signupError;

    final normalizedEmail = email.trim();

    try {
      await _authService.signUp(email: normalizedEmail, password: password);

      accountCreated = true;

      // Keep the email available for the next login,
      // even if the app is closed after verification.
      await _saveLoginEmail(normalizedEmail);

      await _authService.sendEmailVerification();

      if (userName != null && userName.trim().isNotEmpty) {
        await _authService.updateUserName(userName: userName.trim());
      }
    } catch (error) {
      signupError = error;
    } finally {
      if (accountCreated) {
        try {
          await _authService.signOut();
        } catch (error) {
          signupError ??= error;
          debugPrint('Sign out after signup failed: $error');
        }
      }
    }

    if (isClosed) return;

    if (signupError != null) {
      emit(AuthFailure(FirebaseErrorHandler.getMessage(signupError)));
    } else {
      emit(AuthSignupSuccess());
    }
  }

  // Login
  Future<void> login({required String email, required String password}) async {
    emit(AuthLoading(AuthMethod.email));

    try {
      await _authService.signIn(email: email, password: password);

      if (_authService.currentUser?.emailVerified != true) {
        await _authService.signOut();

        if (isClosed) return;

        emit(AuthFailure(AuthError.emailNotVerified));
        return;
      }
      await _clearSavedLoginEmail();

      if (isClosed) return;
      emit(AuthLoginSuccess());
    } catch (error) {
      if (isClosed) return;
      emit(AuthFailure(FirebaseErrorHandler.getMessage(error)));
    }
  }

  // Google Login
  Future<void> loginWithGoogle() async {
    emit(AuthLoading(AuthMethod.google));

    try {
      await _authService.signInWithGoogle();

      if (isClosed) return;
      emit(AuthSocialLoginSuccess());
    } catch (error, stackTrace) {
      debugPrint('GOOGLE LOGIN ERROR: $error');
      debugPrintStack(stackTrace: stackTrace);

      if (isClosed) return;
      emit(AuthFailure(FirebaseErrorHandler.getMessage(error)));
    }
  }

  // Logout
  Future<void> logout() async {
    emit(AuthLoading(AuthMethod.email));

    try {
      await _authService.signOut();

      if (isClosed) return;
      emit(AuthInitial());
    } catch (error) {
      if (isClosed) return;
      emit(AuthFailure(FirebaseErrorHandler.getMessage(error)));
    }
  }

  // Facebook Login
  Future<void> loginWithFacebook() async {
    emit(AuthLoading(AuthMethod.facebook));

    try {
      await _authService.signInWithFacebook();

      if (isClosed) return;
      emit(AuthSocialLoginSuccess());
    } catch (error, stackTrace) {
      debugPrint('FACEBOOK LOGIN ERROR: $error');
      debugPrintStack(stackTrace: stackTrace);

      if (isClosed) return;
      emit(AuthFailure(FirebaseErrorHandler.getMessage(error)));
    }
  }

  // Twitter / X Login
  Future<void> loginWithTwitter() async {
    emit(AuthLoading(AuthMethod.twitter));

    try {
      await _authService.signInWithTwitter();

      if (isClosed) return;
      emit(AuthSocialLoginSuccess());
    } catch (error, stackTrace) {
      debugPrint('TWITTER LOGIN ERROR: $error');
      debugPrintStack(stackTrace: stackTrace);

      if (isClosed) return;
      emit(AuthFailure(FirebaseErrorHandler.getMessage(error)));
    }
  }

  // Guest Login
  Future<void> enterGuestMode() async {
    emit(AuthGuestLoading());

    try {
      await _authService.signInAsGuest();

      if (isClosed) return;

      emit(AuthGuest());
    } catch (error) {
      if (isClosed) return;

      emit(AuthFailure(FirebaseErrorHandler.getMessage(error)));
    }
  }
}
