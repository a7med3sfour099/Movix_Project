import 'package:flutter_test/flutter_test.dart';
import 'package:movixapp/core/network/app_exceptions.dart';
import 'package:movixapp/features/details/cubit/episode_details_state.dart';
import 'package:movixapp/features/details/data/episode_details.dart';

void main() {
  group('EpisodeDetailsState', () {
    const episode = EpisodeDetails(id: 1, name: 'Pilot', overview: 'Overview');

    test('starts with default values', () {
      const state = EpisodeDetailsState();

      expect(state.loading, isFalse);
      expect(state.hasLoaded, isFalse);
      expect(state.error, isNull);
      expect(state.details, isNull);
    });

    test('copyWith updates loading and details', () {
      const state = EpisodeDetailsState();

      final updated = state.copyWith(
        loading: true,
        hasLoaded: true,
        details: episode,
      );

      expect(updated.loading, isTrue);
      expect(updated.hasLoaded, isTrue);
      expect(updated.details, episode);
    });

    test('copyWith preserves existing values by default', () {
      const state = EpisodeDetailsState(
        loading: true,
        hasLoaded: true,
        details: episode,
        error: NetworkException(),
      );

      final updated = state.copyWith();

      expect(updated.loading, isTrue);
      expect(updated.hasLoaded, isTrue);
      expect(updated.details, episode);
      expect(updated.error, isA<NetworkException>());
    });

    test('clears error when clearError is true', () {
      const state = EpisodeDetailsState(error: NetworkException());

      final updated = state.copyWith(clearError: true);

      expect(updated.error, isNull);
    });

    test('clears details when clearDetails is true', () {
      const state = EpisodeDetailsState(details: episode);

      final updated = state.copyWith(clearDetails: true);

      expect(updated.details, isNull);
    });
  });
}
