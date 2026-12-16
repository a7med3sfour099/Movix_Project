import 'package:flutter_test/flutter_test.dart';
import 'package:movixapp/core/network/env_config.dart';

void main() {
  group('EnvConfig', () {
    test('init should complete without throwing an exception', () async {
      await expectLater(EnvConfig.init(), completes);
    });

    test(
      'tmdbAccessToken should return a non-empty token or throw StateError',
      () async {
        await EnvConfig.init();

        try {
          final token = EnvConfig.tmdbAccessToken;

          expect(token, isA<String>());
          expect(token.trim(), isNotEmpty);
        } on StateError catch (error) {
          expect(error.message, contains('TMDB_ACCESS_TOKEN is missing'));
        }
      },
    );
  });
}
