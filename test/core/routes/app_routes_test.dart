import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:movixapp/core/routes/app_routes.dart';

void main() {
  group('AppRoutes', () {
    late Map<String, WidgetBuilder> routes;

    setUp(() {
      routes = AppRoutes.routes;
    });

    test('registers all expected application routes', () {
      expect(
        routes.keys,
        containsAll([
          '/home',
          '/login',
          '/onboarding',
          '/sign-up',
          '/guest-mode-error',
          '/forget-password',
          '/reset-password',
          '/change-password',
          '/edit-profile',
          '/setting',
          '/about-us',
          '/privacy-policy',
          '/terms-and-conditions',
          '/calendar',
          '/email-verified',
          '/email-verification-error',
        ]),
      );

      expect(routes.length, 16);
    });

    test('all registered routes have valid widget builders', () {
      expect(routes, isNotEmpty);

      for (final entry in routes.entries) {
        expect(
          entry.value,
          isA<WidgetBuilder>(),
          reason: 'Route ${entry.key} must have a valid WidgetBuilder',
        );
      }
    });

    test('returns a route map when accessed', () {
      expect(AppRoutes.routes, isA<Map<String, WidgetBuilder>>());
    });
  });
}
