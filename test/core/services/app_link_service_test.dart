import 'dart:async';

import 'package:app_links_platform_interface/app_links_platform_interface.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:movixapp/core/services/app_link_service.dart';

class FakeAppLinksPlatform extends AppLinksPlatform {
  Uri? initialLink;

  final StreamController<Uri> controller = StreamController<Uri>.broadcast();

  @override
  Future<Uri?> getInitialLink() async => initialLink;

  @override
  Stream<Uri> get uriLinkStream => controller.stream;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late FakeAppLinksPlatform fakePlatform;
  late AppLinkService service;

  setUpAll(() {
    fakePlatform = FakeAppLinksPlatform();
    AppLinksPlatform.instance = fakePlatform;
  });

  setUp(() {
    fakePlatform.initialLink = null;
    service = AppLinkService();
  });

  group('AppLinkService', () {
    test('should handle initial password reset link', () async {
      fakePlatform.initialLink = Uri.parse(
        'https://example.com/action?mode=resetPassword&oobCode=reset123',
      );

      String? receivedCode;

      await service.init(
        onPasswordResetLink: (code) => receivedCode = code,
        onEmailVerificationLink: (_) {},
      );

      expect(receivedCode, 'reset123');
    });

    test('should handle initial email verification link', () async {
      fakePlatform.initialLink = Uri.parse(
        'https://example.com/action?mode=verifyEmail&oobCode=verify123',
      );

      String? receivedCode;

      await service.init(
        onPasswordResetLink: (_) {},
        onEmailVerificationLink: (code) => receivedCode = code,
      );

      expect(receivedCode, 'verify123');
    });

    test('should handle nested Firebase action link', () async {
      final nestedLink = Uri(
        scheme: 'https',
        host: 'example.com',
        queryParameters: {'mode': 'resetPassword', 'oobCode': 'nested123'},
      );

      fakePlatform.initialLink = Uri(
        scheme: 'https',
        host: 'movix-project-301f5.firebaseapp.com',
        queryParameters: {'link': nestedLink.toString()},
      );

      String? receivedCode;

      await service.init(
        onPasswordResetLink: (code) => receivedCode = code,
        onEmailVerificationLink: (_) {},
      );

      expect(receivedCode, 'nested123');
    });

    test('should ignore link when oobCode is missing', () async {
      fakePlatform.initialLink = Uri.parse(
        'https://example.com/action?mode=resetPassword',
      );

      var callbackCalled = false;

      await service.init(
        onPasswordResetLink: (_) => callbackCalled = true,
        onEmailVerificationLink: (_) => callbackCalled = true,
      );

      expect(callbackCalled, isFalse);
    });

    test('should ignore unsupported action mode', () async {
      fakePlatform.initialLink = Uri.parse(
        'https://example.com/action?mode=unknown&oobCode=code123',
      );

      var callbackCalled = false;

      await service.init(
        onPasswordResetLink: (_) => callbackCalled = true,
        onEmailVerificationLink: (_) => callbackCalled = true,
      );

      expect(callbackCalled, isFalse);
    });

    test('should handle links received while app is running', () async {
      final receivedCodes = <String>[];

      await service.init(
        onPasswordResetLink: (code) => receivedCodes.add(code),
        onEmailVerificationLink: (_) {},
      );

      fakePlatform.controller.add(
        Uri.parse(
          'https://example.com/action?mode=resetPassword&oobCode=stream123',
        ),
      );

      await Future<void>.delayed(Duration.zero);

      expect(receivedCodes, contains('stream123'));
    });
  });
}
