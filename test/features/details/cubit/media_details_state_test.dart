import 'package:flutter_test/flutter_test.dart';
import 'package:movixapp/core/network/app_exceptions.dart';
import 'package:movixapp/features/details/cubit/media_details_state.dart';

void main() {
  group('MediaDetailsState', () {
    test('starts with default details and tab state', () {
      const state = MediaDetailsState();

      expect(state.loading, isFalse);
      expect(state.details, isNull);
      expect(state.error, isNull);
      expect(state.selectedTab, 0);
    });

    test('copyWith updates selection and clears nullable values when asked',
        () {
      const state = MediaDetailsState(
        loading: true,
        error: NetworkException(),
        selectedTab: 1,
      );
      final updated = state.copyWith(
        loading: false,
        clearError: true,
        selectedTab: 0,
      );

      expect(updated.loading, isFalse);
      expect(updated.error, isNull);
      expect(updated.selectedTab, 0);
      expect(updated.details, isNull);
    });
  });
}
