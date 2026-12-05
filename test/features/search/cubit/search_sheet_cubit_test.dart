import 'package:flutter_test/flutter_test.dart';
import 'package:movixapp/core/network/result.dart';
import 'package:movixapp/features/search/cubit/search_sheet_cubit.dart';
import 'package:movixapp/features/search/data/search_api.dart';
import 'package:movixapp/features/search/data/search_filters.dart';

class FakeSearchApi extends SearchApi {
  int genreCalls = 0;
  SearchType? lastType;

  List<String> genreResults = ['Action', 'Comedy', 'Drama'];

  FakeSearchApi() : super();

  @override
  Future<Result<List<String>>> genreNames(SearchType type) async {
    genreCalls++;
    lastType = type;
    return Success(genreResults);
  }
}

void main() {
  group('SearchFilterSheetCubit', () {
    // 1. loadGenres()
    test('loads genres successfully', () async {
      final api = FakeSearchApi();
      final cubit = SearchFilterSheetCubit(
        initial: const SearchFilters(),
        api: api,
      );

      await cubit.loadGenres();

      expect(api.genreCalls, 1);
      expect(api.lastType, SearchType.all);
      expect(cubit.state.genres, ['Action', 'Comedy', 'Drama']);
      expect(cubit.state.loadingGenres, false);
      expect(cubit.state.genreError, isNull);

      await cubit.close();
    });

    // 2. setType()
    test('changes type and clears selected genres', () async {
      final api = FakeSearchApi();
      final cubit = SearchFilterSheetCubit(
        initial: const SearchFilters(genres: {'Action'}),
        api: api,
      );

      cubit.setType(SearchType.movies);
      await Future<void>.delayed(Duration.zero);

      expect(cubit.state.draft.type, SearchType.movies);
      expect(cubit.state.draft.genres, isEmpty);
      expect(cubit.state.genres, ['Action', 'Comedy', 'Drama']);
      expect(api.genreCalls, 1);
      expect(api.lastType, SearchType.movies);

      await cubit.close();
    });

    // 3. toggleGenre()
    test('toggles genre selection', () async {
      final cubit = SearchFilterSheetCubit(
        initial: const SearchFilters(),
        api: FakeSearchApi(),
      );

      cubit.toggleGenre('Action');

      expect(cubit.state.draft.genres, contains('Action'));

      cubit.toggleGenre('Action');

      expect(cubit.state.draft.genres, isEmpty);

      await cubit.close();
    });

    // 4. setDecade()
    test('sets and clears selected decade', () async {
      final cubit = SearchFilterSheetCubit(
        initial: const SearchFilters(),
        api: FakeSearchApi(),
      );

      cubit.setDecade(2020);
      expect(cubit.state.draft.decade, 2020);

      cubit.setDecade(null);
      expect(cubit.state.draft.decade, isNull);

      await cubit.close();
    });

    // 5. setMinRating()
    test('updates minimum rating', () async {
      final cubit = SearchFilterSheetCubit(
        initial: const SearchFilters(),
        api: FakeSearchApi(),
      );

      cubit.setMinRating(7.5);

      expect(cubit.state.draft.minRating, 7.5);

      await cubit.close();
    });

    // 6. reset()
    test('resets filters and reloads genres', () async {
      final api = FakeSearchApi();
      final cubit = SearchFilterSheetCubit(
        initial: const SearchFilters(
          type: SearchType.movies,
          genres: {'Action'},
          minRating: 8.0,
          decade: 2020,
        ),
        api: api,
      );

      cubit.reset();
      await Future<void>.delayed(Duration.zero);

      expect(cubit.state.draft.type, SearchType.all);
      expect(cubit.state.draft.genres, isEmpty);
      expect(cubit.state.draft.minRating, 0);
      expect(cubit.state.draft.decade, isNull);
      expect(cubit.state.draft.arabicOnly, false);
      expect(cubit.state.genres, ['Action', 'Comedy', 'Drama']);
      expect(cubit.state.loadingGenres, false);
      expect(api.genreCalls, 1);
      expect(api.lastType, SearchType.all);

      await cubit.close();
    });
  });

  group('SearchSortSheetCubit', () {
    // 7. toggleDirection()
    test('toggles sort direction', () async {
      final cubit = SearchSortSheetCubit(
        sort: SearchSort.rating,
        ascending: false,
      );

      cubit.toggleDirection();

      expect(cubit.state.sort, SearchSort.rating);
      expect(cubit.state.ascending, true);

      await cubit.close();
    });

    // 8. selectSort()
    test('selects sort option and preserves direction', () async {
      final cubit = SearchSortSheetCubit(
        sort: SearchSort.popularity,
        ascending: true,
      );

      cubit.selectSort(SearchSort.releaseDate);

      expect(cubit.state.sort, SearchSort.releaseDate);
      expect(cubit.state.ascending, true);

      await cubit.close();
    });
  });
}
