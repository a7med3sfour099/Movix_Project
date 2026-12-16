import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:movixapp/core/routes/nav_key.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('NavKey', () {
    test('should provide a GlobalKey for NavigatorState', () {
      expect(NavKey.navigatorKey, isA<GlobalKey<NavigatorState>>());
    });

    test('should return the same key instance', () {
      final firstReference = NavKey.navigatorKey;

      expect(NavKey.navigatorKey, same(firstReference));
    });

    test('navigator key should have no current state before attachment', () {
      expect(NavKey.navigatorKey.currentState, isNull);
    });
  });
}
