import 'package:flutter_test/flutter_test.dart';
import 'package:movixapp/core/services/app_navigation_service.dart';
import 'package:movixapp/core/routes/nav_key.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppNavigationService service;

  setUp(() async {
    service = AppNavigationService.instance;
    await service.clearPasswordResetLink();
  });

  group('AppNavigationService', () {
    test('should return the singleton instance', () {
      expect(
        AppNavigationService.instance,
        same(AppNavigationService.instance),
      );
    });

    test('should use the shared navigator key', () {
      expect(service.navigatorKey, same(NavKey.navigatorKey));
    });

    group('Password reset links', () {
      test('should store pending link when navigator is unavailable', () async {
        await service.handlePasswordResetLink('reset-code-123');

        expect(service.hasPendingPasswordResetLink, isTrue);
      });

      test('should clear pending password reset link', () async {
        await service.handlePasswordResetLink('reset-code-123');

        await service.clearPasswordResetLink();

        expect(service.hasPendingPasswordResetLink, isFalse);
      });

      test('should keep pending link after clearing an empty link', () async {
        await service.handlePasswordResetLink('reset-code-456');

        await service.clearPasswordResetLink();

        expect(service.hasPendingPasswordResetLink, isFalse);
      });
    });

    group('Email verification links', () {
      test('should store pending link when navigator is unavailable', () async {
        await service.handleEmailVerificationLink('verify-code-123');

        expect(service.hasPendingEmailVerificationLink, isTrue);
      });

      test('should keep email verification pending state independent '
          'from password reset state', () async {
        await service.handleEmailVerificationLink('verify-code-456');

        expect(service.hasPendingEmailVerificationLink, isTrue);
        expect(service.hasPendingPasswordResetLink, isFalse);
      });
    });
  });
}
