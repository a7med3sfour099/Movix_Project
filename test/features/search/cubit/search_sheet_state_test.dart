import 'package:flutter_test/flutter_test.dart';
import 'package:movixapp/core/network/app_exceptions.dart';
import 'package:movixapp/features/search/data/search_filters.dart';
import 'package:movixapp/features/search/cubit/search_sheet_state.dart';

void main() {
  group('SearchFilterSheetState', () {
    test('copyWith updates state and clears genre error', () {
      final state = SearchFilterSheetState(
        draft: const SearchFilters(),
        genres: ['Action'],
        loadingGenres: true,
        genreError: const NetworkException(),
      );

      final updated = state.copyWith(
        genres: ['Comedy', 'Drama'],
        loadingGenres: false,
        clearGenreError: true,
      );

      expect(updated.genres, ['Comedy', 'Drama']);
      expect(updated.loadingGenres, false);
      expect(updated.genreError, isNull);
      expect(updated.draft, state.draft);
    });
  });
}