import 'package:flutter_test/flutter_test.dart';
import 'package:movixapp/core/utils/auth_validators.dart';
import 'package:movixapp/l10n/app_localizations_en.dart';

void main() {
  final l10n = AppLocalizationsEn();

  group('AuthValidators', () {
    group('validateName', () {
      test('should return error when name is null', () {
        expect(
          AuthValidators.validateName(null, l10n),
          l10n.validationNameRequired,
        );
      });

      test('should return error when name is empty', () {
        expect(
          AuthValidators.validateName('', l10n),
          l10n.validationNameRequired,
        );
      });

      test('should return error when name contains spaces only', () {
        expect(
          AuthValidators.validateName('   ', l10n),
          l10n.validationNameRequired,
        );
      });

      test('should return error when name is shorter than 3 characters', () {
        expect(
          AuthValidators.validateName('Al', l10n),
          l10n.validationNameTooShort,
        );
      });

      test('should return error when name starts with a number', () {
        expect(
          AuthValidators.validateName('1Ahmed', l10n),
          l10n.validationNameStartsWithNumber,
        );
      });

      test('should return null for a valid name', () {
        expect(AuthValidators.validateName('Ahmed', l10n), isNull);
      });
    });

    group('validateEmail', () {
      test('should return error when email is null', () {
        expect(
          AuthValidators.validateEmail(null, l10n),
          l10n.validationEmailRequired,
        );
      });

      test('should return error when email is empty', () {
        expect(
          AuthValidators.validateEmail('', l10n),
          l10n.validationEmailRequired,
        );
      });

      test('should return error for invalid email', () {
        expect(
          AuthValidators.validateEmail('invalid-email', l10n),
          l10n.validationInvalidEmail,
        );
      });

      test('should return null for valid email', () {
        expect(AuthValidators.validateEmail('ahmed@example.com', l10n), isNull);
      });

      test('should accept email with surrounding spaces', () {
        expect(
          AuthValidators.validateEmail(' ahmed@example.com ', l10n),
          isNull,
        );
      });
    });

    group('validateStrongPassword', () {
      test('should return error when password is null', () {
        expect(
          AuthValidators.validateStrongPassword(null, l10n),
          l10n.validationPasswordRequired,
        );
      });

      test('should return error when password is empty', () {
        expect(
          AuthValidators.validateStrongPassword('', l10n),
          l10n.validationPasswordRequired,
        );
      });

      test('should require uppercase letter', () {
        expect(
          AuthValidators.validateStrongPassword('abcdef1!', l10n),
          l10n.validationPasswordUppercase,
        );
      });

      test('should require lowercase letter', () {
        expect(
          AuthValidators.validateStrongPassword('ABCDEFG1!', l10n),
          l10n.validationPasswordLowercase,
        );
      });

      test('should require at least 8 characters', () {
        expect(
          AuthValidators.validateStrongPassword('Ab1!', l10n),
          l10n.validationPasswordMinLength,
        );
      });

      test('should require a number', () {
        expect(
          AuthValidators.validateStrongPassword('Abcdefgh!', l10n),
          l10n.validationPasswordNumber,
        );
      });

      test('should require a special character', () {
        expect(
          AuthValidators.validateStrongPassword('Abcdefg1', l10n),
          l10n.validationPasswordSpecialCharacter,
        );
      });

      test('should return null for a strong password', () {
        expect(
          AuthValidators.validateStrongPassword('Ahmed123!', l10n),
          isNull,
        );
      });
    });

    group('validateConfirmPassword', () {
      test('should require confirmation password', () {
        expect(
          AuthValidators.validateConfirmPassword(null, 'Ahmed123!', l10n),
          l10n.validationConfirmPassword,
        );
      });

      test('should return error when passwords do not match', () {
        expect(
          AuthValidators.validateConfirmPassword('Ahmed123', 'Ahmed123!', l10n),
          l10n.validationPasswordsMismatch,
        );
      });

      test('should return null when passwords match', () {
        expect(
          AuthValidators.validateConfirmPassword(
            'Ahmed123!',
            'Ahmed123!',
            l10n,
          ),
          isNull,
        );
      });
    });

    group('validateCurrentPassword', () {
      test('should require current password', () {
        expect(
          AuthValidators.validateCurrentPassword(null, l10n),
          l10n.validationCurrentPasswordRequired,
        );
      });

      test('should reject empty current password', () {
        expect(
          AuthValidators.validateCurrentPassword('   ', l10n),
          l10n.validationCurrentPasswordRequired,
        );
      });

      test('should accept non-empty current password', () {
        expect(
          AuthValidators.validateCurrentPassword('Ahmed123!', l10n),
          isNull,
        );
      });
    });

    group('loginPassword', () {
      test('should require password', () {
        expect(
          AuthValidators.loginPassword(null, l10n),
          l10n.validationPasswordRequired,
        );
      });

      test('should reject empty password', () {
        expect(
          AuthValidators.loginPassword('', l10n),
          l10n.validationPasswordRequired,
        );
      });

      test('should accept non-empty password', () {
        expect(AuthValidators.loginPassword('123', l10n), isNull);
      });
      test('should require confirmation when password is empty', () {
        expect(
          AuthValidators.validateConfirmPassword('', 'Ahmed123!', l10n),
          l10n.validationConfirmPassword,
        );
      });
      test('should accept valid name with surrounding spaces', () {
        expect(AuthValidators.validateName(' Ahmed ', l10n), isNull);
      });
    });
  });
}
