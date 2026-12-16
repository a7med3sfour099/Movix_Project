import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:movixapp/core/routes/auth_keys.dart';

void main() {
  group('AuthKeys', () {
    test('should provide a login form key', () {
      expect(AuthKeys.loginFormKey, isA<GlobalKey<FormState>>());
    });

    test('should provide a signup form key', () {
      expect(AuthKeys.signupFormKey, isA<GlobalKey<FormState>>());
    });

    test('login and signup keys should be different', () {
      expect(AuthKeys.loginFormKey, isNot(same(AuthKeys.signupFormKey)));
    });

    test('login key should remain the same instance', () {
      final firstReference = AuthKeys.loginFormKey;

      expect(AuthKeys.loginFormKey, same(firstReference));
    });

    test('signup key should remain the same instance', () {
      final firstReference = AuthKeys.signupFormKey;

      expect(AuthKeys.signupFormKey, same(firstReference));
    });
  });
}
