import 'package:flutter_test/flutter_test.dart';
import 'package:movixapp/core/utils/auth_validators.dart';

void main() {
  group('AuthValidators', () {
    group('validateName', () {
      test('should return error when name is null', () {
        expect(AuthValidators.validateName(null), 'Name is required');
      });

      test('should return error when name is empty', () {
        expect(AuthValidators.validateName(''), 'Name is required');
      });

      test('should return error when name contains spaces only', () {
        expect(AuthValidators.validateName('   '), 'Name is required');
      });

      test('should return error when name is shorter than 3 characters', () {
        expect(AuthValidators.validateName('Al'), 'Name is too short');
      });

      test('should return error when name starts with a number', () {
        expect(
          AuthValidators.validateName('1Ahmed'),
          'Name cannot start with a number',
        );
      });

      test('should return null for a valid name', () {
        expect(AuthValidators.validateName('Ahmed'), isNull);
      });
    });

    group('validateEmail', () {
      test('should return error when email is null', () {
        expect(AuthValidators.validateEmail(null), 'Email is required');
      });

      test('should return error when email is empty', () {
        expect(AuthValidators.validateEmail(''), 'Email is required');
      });

      test('should return error for invalid email', () {
        expect(AuthValidators.validateEmail('invalid-email'), 'Invalid email');
      });

      test('should return null for valid email', () {
        expect(AuthValidators.validateEmail('ahmed@example.com'), isNull);
      });

      test('should accept email with surrounding spaces', () {
        expect(AuthValidators.validateEmail(' ahmed@example.com '), isNull);
      });
    });

    group('validateStrongPassword', () {
      test('should return error when password is null', () {
        expect(
          AuthValidators.validateStrongPassword(null),
          'Password is required',
        );
      });

      test('should return error when password is empty', () {
        expect(
          AuthValidators.validateStrongPassword(''),
          'Password is required',
        );
      });

      test('should require uppercase letter', () {
        expect(
          AuthValidators.validateStrongPassword('abcdef1!'),
          'Password must contain an uppercase letter',
        );
      });

      test('should require lowercase letter', () {
        expect(
          AuthValidators.validateStrongPassword('ABCDEFG1!'),
          'Password must contain a lowercase letter',
        );
      });

      test('should require at least 8 characters', () {
        expect(
          AuthValidators.validateStrongPassword('Ab1!'),
          'Password must be at least 8 characters',
        );
      });

      test('should require a number', () {
        expect(
          AuthValidators.validateStrongPassword('Abcdefgh!'),
          'Password must contain a number',
        );
      });

      test('should require a special character', () {
        expect(
          AuthValidators.validateStrongPassword('Abcdefg1'),
          'Password must contain a special character',
        );
      });

      test('should return null for a strong password', () {
        expect(AuthValidators.validateStrongPassword('Ahmed123!'), isNull);
      });
    });

    group('validateConfirmPassword', () {
      test('should require confirmation password', () {
        expect(
          AuthValidators.validateConfirmPassword(null, 'Ahmed123!'),
          'Confirm your password',
        );
      });

      test('should return error when passwords do not match', () {
        expect(
          AuthValidators.validateConfirmPassword('Ahmed123', 'Ahmed123!'),
          'Passwords do not match',
        );
      });

      test('should return null when passwords match', () {
        expect(
          AuthValidators.validateConfirmPassword('Ahmed123!', 'Ahmed123!'),
          isNull,
        );
      });
    });

    group('validateCurrentPassword', () {
      test('should require current password', () {
        expect(
          AuthValidators.validateCurrentPassword(null),
          'Please enter your current password',
        );
      });

      test('should reject empty current password', () {
        expect(
          AuthValidators.validateCurrentPassword('   '),
          'Please enter your current password',
        );
      });

      test('should accept non-empty current password', () {
        expect(AuthValidators.validateCurrentPassword('Ahmed123!'), isNull);
      });
    });

    group('loginPassword', () {
      test('should require password', () {
        expect(AuthValidators.loginPassword(null), 'Password is required');
      });

      test('should reject empty password', () {
        expect(AuthValidators.loginPassword(''), 'Password is required');
      });

      test('should accept non-empty password', () {
        expect(AuthValidators.loginPassword('123'), isNull);
      });
    });
  });
}
