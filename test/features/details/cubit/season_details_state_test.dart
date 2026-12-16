import 'package:flutter_test/flutter_test.dart';
import 'package:movixapp/core/network/app_exceptions.dart';
import 'package:movixapp/features/details/cubit/season_details_state.dart';
import 'package:movixapp/features/details/data/season_details.dart';

void main() {
  group('SeasonDetailsState', () {
    const season = SeasonDetails(
      id: 1,
      seasonNumber: 1,
      name: 'Season 1',
      overview: '',
      episodes: [
        SeasonEpisode(id: 10, episodeNumber: 1, name: 'Pilot', overview: ''),
      ],
    );

    test('starts with default values', () {
      const state = SeasonDetailsState();

      expect(state.loading, isFalse);
      expect(state.hasLoaded, isFalse);
      expect(state.error, isNull);
      expect(state.details, isNull);
      expect(state.isEmpty, isFalse);
    });

    test('copyWith updates state values', () {
      const state = SeasonDetailsState();

      final updated = state.copyWith(
        loading: true,
        hasLoaded: true,
        details: season,
      );

      expect(updated.loading, isTrue);
      expect(updated.hasLoaded, isTrue);
      expect(updated.details, season);
      expect(updated.isEmpty, isFalse);
    });

    test('copyWith preserves existing values by default', () {
      const state = SeasonDetailsState(
        loading: true,
        hasLoaded: true,
        details: season,
        error: NetworkException(),
      );

      final updated = state.copyWith();

      expect(updated.loading, isTrue);
      expect(updated.hasLoaded, isTrue);
      expect(updated.details, season);
      expect(updated.error, isA<NetworkException>());
    });

    test('clears error when clearError is true', () {
      const state = SeasonDetailsState(error: NetworkException());

      final updated = state.copyWith(clearError: true);

      expect(updated.error, isNull);
    });

    test('clears details when clearDetails is true', () {
      const state = SeasonDetailsState(details: season);

      final updated = state.copyWith(clearDetails: true);

      expect(updated.details, isNull);
    });

    test('isEmpty is true after successful load with no episodes', () {
      const state = SeasonDetailsState(
        hasLoaded: true,
        details: SeasonDetails(
          id: 2,
          seasonNumber: 2,
          name: 'Empty season',
          overview: '',
        ),
      );

      expect(state.isEmpty, isTrue);
    });

    test('isEmpty is false while loading or when request failed', () {
      const loadingState = SeasonDetailsState(loading: true, hasLoaded: true);
      const errorState = SeasonDetailsState(
        hasLoaded: true,
        error: NetworkException(),
      );

      expect(loadingState.isEmpty, isFalse);
      expect(errorState.isEmpty, isFalse);
    });
  });
}
