import 'package:flutter_test/flutter_test.dart';
import 'package:movixapp/features/home/cubit/catalog_filter_state.dart';

void main() {
  group('CatalogFilterState', () {
    test('uses default values', () {
      const state = CatalogFilterState();

      expect(state.genreIds, isEmpty);
      expect(state.sort, CatalogSort.popular);
      expect(state.arabicOnly, isFalse);
    });

    test('copyWith updates genre IDs', () {
      const state = CatalogFilterState();

      final updated = state.copyWith(genreIds: {28, 12});

      expect(updated.genreIds, {28, 12});
      expect(updated.sort, CatalogSort.popular);
      expect(updated.arabicOnly, isFalse);
    });

    test('copyWith updates sort', () {
      const state = CatalogFilterState();

      final updated = state.copyWith(sort: CatalogSort.newest);

      expect(updated.sort, CatalogSort.newest);
      expect(updated.genreIds, isEmpty);
      expect(updated.arabicOnly, isFalse);
    });

    test('copyWith updates Arabic filter', () {
      const state = CatalogFilterState();

      final updated = state.copyWith(arabicOnly: true);

      expect(updated.arabicOnly, isTrue);
    });

    test('copyWith preserves unchanged values', () {
      const state = CatalogFilterState(
        genreIds: {28, 12},
        sort: CatalogSort.topRated,
        arabicOnly: true,
      );

      final updated = state.copyWith(sort: CatalogSort.newest);

      expect(updated.genreIds, {28, 12});
      expect(updated.sort, CatalogSort.newest);
      expect(updated.arabicOnly, isTrue);
    });

    test('copyWith can update all values together', () {
      const state = CatalogFilterState();

      final updated = state.copyWith(
        genreIds: {35, 18},
        sort: CatalogSort.newest,
        arabicOnly: true,
      );

      expect(updated.genreIds, {35, 18});
      expect(updated.sort, CatalogSort.newest);
      expect(updated.arabicOnly, isTrue);
    });
  });
}
