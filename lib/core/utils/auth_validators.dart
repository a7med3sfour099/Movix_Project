import 'package:movixapp/l10n/app_localizations.dart';

class AuthValidators {
  // Name validation
  static String? validateName(String? value, AppLocalizations l10n) {
    if (value == null || value.trim().isEmpty) {
      return l10n.validationNameRequired;
    }
    if (value.trim().length < 3) {
      return l10n.validationNameTooShort;
    }
    if (RegExp(r'^[0-9]').hasMatch(value.trim())) {
      return l10n.validationNameStartsWithNumber;
    }
    return null;
  }

  // Email validation
  static String? validateEmail(String? value, AppLocalizations l10n) {
    if (value == null || value.trim().isEmpty) {
      return l10n.validationEmailRequired;
    }
    if (!RegExp(
      r'^[\w\-\.]+@([\w\-]+\.)+[a-zA-Z]{2,}$',
    ).hasMatch(value.trim())) {
      return l10n.validationInvalidEmail;
    }
    return null;
  }

  // Password validation
  static String? validateStrongPassword(String? value, AppLocalizations l10n) {
    if (value == null || value.trim().isEmpty) {
      return l10n.validationPasswordRequired;
    }

    final password = value.trim();

    if (!RegExp(r'[A-Z]').hasMatch(password)) {
      return l10n.validationPasswordUppercase;
    }
    if (!RegExp(r'[a-z]').hasMatch(password)) {
      return l10n.validationPasswordLowercase;
    }
    if (password.length < 8) {
      return l10n.validationPasswordMinLength;
    }
    if (!RegExp(r'[0-9]').hasMatch(password)) {
      return l10n.validationPasswordNumber;
    }
    if (!RegExp(r'[^a-zA-Z0-9]').hasMatch(password)) {
      return l10n.validationPasswordSpecialCharacter;
    }

    return null;
  }

  // Confirm password validation
  static String? validateConfirmPassword(
    String? value,
    String password,
    AppLocalizations l10n,
  ) {
    if (value == null || value.isEmpty) {
      return l10n.validationConfirmPassword;
    }
    if (value != password) {
      return l10n.validationPasswordsMismatch;
    }
    return null;
  }

  // Current password validation
  static String? validateCurrentPassword(String? value, AppLocalizations l10n) {
    if (value == null || value.trim().isEmpty) {
      return l10n.validationCurrentPasswordRequired;
    }
    return null;
  }

  // Login password validation
  static String? loginPassword(String? value, AppLocalizations l10n) {
    if (value == null || value.isEmpty) {
      return l10n.validationPasswordRequired;
    }
    return null;
  }
}
