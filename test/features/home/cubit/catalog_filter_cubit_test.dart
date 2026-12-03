import 'package:flutter_test/flutter_test.dart';
import 'package:movixapp/features/home/cubit/catalog_filter_cubit.dart';
import 'package:movixapp/features/home/cubit/catalog_filter_state.dart';

void main() {
  late CatalogFilterCubit cubit;

  setUp(() {
    cubit = CatalogFilterCubit();
  });

  tearDown(() {
    cubit.close();
  });

  group('CatalogFilterCubit', () {
    test('initial state should have default values', () {
      expect(cubit.state.genreIds, isEmpty);
      expect(cubit.state.sort, CatalogSort.popular);
      expect(cubit.state.arabicOnly, isFalse);
    });

    test('applyGenres should update selected genres', () {
      cubit.applyGenres({28, 12});

      expect(cubit.state.genreIds, {28, 12});
    });

    test('applyGenres should copy the provided set', () {
      final genres = {28, 12};

      cubit.applyGenres(genres);
      genres.add(35);

      expect(cubit.state.genreIds, {28, 12});
    });

    test('applyGenres should clear genres when given an empty set', () {
      cubit.applyGenres({28, 12});
      cubit.applyGenres({});

      expect(cubit.state.genreIds, isEmpty);
    });

    test('selectSort should update sorting option', () {
      cubit.selectSort(CatalogSort.topRated);

      expect(cubit.state.sort, CatalogSort.topRated);

      cubit.selectSort(CatalogSort.newest);

      expect(cubit.state.sort, CatalogSort.newest);
    });

    test('toggleArabic should toggle Arabic filter on and off', () {
      cubit.toggleArabic();
      expect(cubit.state.arabicOnly, isTrue);

      cubit.toggleArabic();
      expect(cubit.state.arabicOnly, isFalse);
    });

    test('default parameters should use popularity sorting', () {
      final params = cubit.state.toParams(isMovie: true);

      expect(params['sort_by'], 'popularity.desc');
      expect(params.containsKey('with_genres'), isFalse);
      expect(params.containsKey('with_original_language'), isFalse);
    });

    test('should join selected genre IDs with pipe', () {
      cubit.applyGenres({28, 12});

      final params = cubit.state.toParams(isMovie: true);

      expect(params['with_genres'], '28|12');
    });

    test('should filter Arabic content', () {
      cubit.toggleArabic();

      final params = cubit.state.toParams(isMovie: true);

      expect(params['with_original_language'], 'ar');
    });

    test('newest movie sorting should use release date', () {
      cubit.selectSort(CatalogSort.newest);

      final params = cubit.state.toParams(isMovie: true);

      expect(params['sort_by'], 'primary_release_date.desc');
      expect(params.containsKey('primary_release_date.lte'), isTrue);
      expect(params['vote_count.gte'], 10);
    });

    test('newest TV sorting should use first air date', () {
      cubit.selectSort(CatalogSort.newest);

      final params = cubit.state.toParams(isMovie: false);

      expect(params['sort_by'], 'first_air_date.desc');
      expect(params.containsKey('first_air_date.lte'), isTrue);
      expect(params['vote_count.gte'], 10);
    });

    test('top rated sorting currently maps to popularity sorting', () {
      cubit.selectSort(CatalogSort.topRated);

      final params = cubit.state.toParams(isMovie: true);

      expect(params['sort_by'], 'popularity.desc');
    });
  });
}
