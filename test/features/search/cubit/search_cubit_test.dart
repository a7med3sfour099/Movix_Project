
import 'package:flutter_test/flutter_test.dart';
import 'package:dio/dio.dart';
import 'package:movixapp/core/network/app_exceptions.dart';

import 'package:movixapp/features/search/cubit/search_cubit.dart';
import 'package:movixapp/features/search/data/search_api.dart';
import 'package:movixapp/features/search/data/search_filters.dart';
import 'package:movixapp/features/search/data/search_result.dart';
import 'package:movixapp/core/network/result.dart';

class FakeSearchApi implements SearchApiDataSource {
  int searchCalls = 0;
  int discoverCalls = 0;

  String? lastQuery;
  SearchType? lastType;
  SearchFilters? lastFilters;

  List<SearchResult> searchResults = [];
  List<SearchResult> discoverResults = [];

  @override
  Future<Result<List<SearchResult>>> search(
    String query,
    SearchType type, {
    int maxPages = 5,
    CancelToken? cancelToken,
  }) async {
    searchCalls++;
    lastQuery = query;
    lastType = type;

    return Success(searchResults);
  }

  @override
  Future<Result<List<SearchResult>>> discover(
    SearchFilters filters, {
    int maxPages = 5,
    CancelToken? cancelToken,
  }) async {
    discoverCalls++;
    lastFilters = filters;

    return Success(discoverResults);
  }
  @override
Future<Result<List<String>>> genreNames(SearchType type) async {
  return const Success([]);
}
}

void main() {
  group('SearchCubit', () {

    // 1. Constructor
    test('starts with initial state', () async {
      final cubit = SearchCubit();

      expect(cubit.state.query, '');
      expect(cubit.state.filters.type, SearchType.all);
      expect(cubit.state.sort, SearchSort.popularity);
      expect(cubit.state.ascending, false);
      expect(cubit.state.loading, false);
      expect(cubit.state.error, isNull);
      expect(cubit.state.results, isEmpty);

      await cubit.close();
    });

    // 2. search()
    test('searches with correct trimmed query and stores results', () async {
      final fakeApi = FakeSearchApi();

      fakeApi.searchResults = [
        const SearchResult(
          id: 1,
          type: 'movie',
          title: 'Batman',
          date: '2022-03-04',
          rating: 7.5,
          genreIds: [],
          year: 2022,
        ),
      ];

      final cubit = SearchCubit(api: fakeApi);

      await cubit.search('  Batman  ');

      expect(fakeApi.searchCalls, 1);
      expect(fakeApi.lastQuery, 'Batman');
      expect(fakeApi.lastType, SearchType.all);

      expect(cubit.state.query, 'Batman');
      expect(cubit.state.results.length, 1);
      expect(cubit.state.results.first.title, 'Batman');
      expect(cubit.state.loading, false);
      expect(cubit.state.error, isNull);

      await cubit.close();
    });

    // 3. applyFilters()
    test('discovers results when filters are applied without query', () async {
      final fakeApi = FakeSearchApi();
      final cubit = SearchCubit(api: fakeApi);

      final filters = const SearchFilters(
        type: SearchType.movies,
        minRating: 7.0,
      );

      cubit.applyFilters(filters);

      await Future<void>.delayed(Duration.zero);

      expect(fakeApi.discoverCalls, 1);
      expect(fakeApi.lastFilters, filters);
      expect(fakeApi.searchCalls, 0);

      expect(cubit.state.filters.type, SearchType.movies);
      expect(cubit.state.loading, false);

      await cubit.close();
    });

    // 4. retry()
    test('retries the current search', () async {
      final fakeApi = FakeSearchApi();
      final cubit = SearchCubit(api: fakeApi);

      await cubit.search('Batman');
      await cubit.retry();

      expect(fakeApi.searchCalls, 2);
      expect(fakeApi.lastQuery, 'Batman');
      expect(cubit.state.query, 'Batman');
      expect(cubit.state.loading, false);

      await cubit.close();
    });

    // 5. submitSearch()
    test('submitSearch cancels debounce and searches immediately', () async {
      final fakeApi = FakeSearchApi();
      final cubit = SearchCubit(api: fakeApi);

      cubit.debounceSearch(
        'Batman',
        const Duration(seconds: 5),
      );

      cubit.submitSearch('Batman');

      await Future<void>.delayed(Duration.zero);

      expect(fakeApi.searchCalls, 1);
      expect(fakeApi.lastQuery, 'Batman');
      expect(cubit.state.loading, false);

      await cubit.close();
    });

    // 6. useSearch()
    test('useSearch updates controller and starts search', () async {
      final fakeApi = FakeSearchApi();
      final cubit = SearchCubit(api: fakeApi);

      cubit.useSearch('Batman');

      await Future<void>.delayed(Duration.zero);

      expect(cubit.searchController.text, 'Batman');
      expect(cubit.searchController.selection.baseOffset, 6);

      expect(fakeApi.searchCalls, 1);
      expect(fakeApi.lastQuery, 'Batman');

      await cubit.close();
    });

    // 7. applySort()
    test('sorts results by rating in descending order', () async {
      final fakeApi = FakeSearchApi();

      fakeApi.searchResults = [
        const SearchResult(
          id: 1,
          type: 'movie',
          title: 'Batman',
          date: '2022-03-04',
          rating: 7.0,
          genreIds: [],
        ),
        const SearchResult(
          id: 2,
          type: 'movie',
          title: 'Superman',
          date: '2025-07-11',
          rating: 9.0,
          genreIds: [],
        ),
        const SearchResult(
          id: 3,
          type: 'movie',
          title: 'Joker',
          date: '2019-10-04',
          rating: 8.0,
          genreIds: [],
        ),
      ];

      final cubit = SearchCubit(api: fakeApi);

      await cubit.search('Batman');

      cubit.applySort(SearchSort.rating, false);

      expect(cubit.state.sort, SearchSort.rating);
      expect(cubit.state.ascending, false);

      expect(
        cubit.state.visible.map((r) => r.title).toList(),
        ['Superman', 'Joker', 'Batman'],
      );

      await cubit.close();
    });

    // 8. showLoading()
    test('showLoading trims query and clears previous error', () async {
      final cubit = SearchCubit();

      cubit.emit(
        const SearchState(
          query: 'Batman',
          error: NetworkException(),
        ),
      );

      cubit.showLoading('  Superman  ');

      expect(cubit.state.query, 'Superman');
      expect(cubit.state.loading, true);
      expect(cubit.state.error, isNull);

      await cubit.close();
    });

    // 9. initialize()
    test('initialize starts search with initial text', () async {
      final fakeApi = FakeSearchApi();
      final cubit = SearchCubit(api: fakeApi);

      cubit.initialize('Batman');

      await Future<void>.delayed(Duration.zero);

      expect(fakeApi.searchCalls, 1);
      expect(fakeApi.lastQuery, 'Batman');
      expect(cubit.state.query, 'Batman');
      expect(cubit.state.loading, false);

      await cubit.close();
    });

    // 10. debounceSearch()
    test('debounceSearch executes only the latest search', () async {
      final fakeApi = FakeSearchApi();
      final cubit = SearchCubit(api: fakeApi);

      cubit.debounceSearch(
        'Bat',
        const Duration(milliseconds: 100),
      );

      cubit.debounceSearch(
        'Batman',
        const Duration(milliseconds: 10),
      );

      await Future<void>.delayed(
        const Duration(milliseconds: 30),
      );

      expect(fakeApi.searchCalls, 1);
      expect(fakeApi.lastQuery, 'Batman');

      await cubit.close();
    });

    // 11. close()
    test('close cancels pending debounce', () async {
      final fakeApi = FakeSearchApi();
      final cubit = SearchCubit(api: fakeApi);

      cubit.debounceSearch(
        'Batman',
        const Duration(milliseconds: 100),
      );

      await cubit.close();

      await Future<void>.delayed(
        const Duration(milliseconds: 150),
      );

      expect(fakeApi.searchCalls, 0);
    });
  });
  // 12. SearchState.copyWith()
test('copyWith updates state values', () {
  const state = SearchState(query: 'Batman');

  final updated = state.copyWith(
    query: 'Superman',
    loading: true,
    clearError: true,
  );

  expect(updated.query, 'Superman');
  expect(updated.loading, true);
  expect(updated.error, isNull);
});

// 13. SearchState.browsing
test('browsing returns true when query is empty and filters are active', () {
  const state = SearchState(
    filters: SearchFilters(minRating: 7.0),
  );

  expect(state.browsing, true);
});

// 14. SearchState.genreOptions
test('genreOptions returns an empty list when there are no results', () {
  const state = SearchState();

  expect(state.genreOptions, isEmpty);
});

// 15. SearchState.maxRating
test('maxRating returns the highest result rating', () {
  const state = SearchState(
    results: [
      SearchResult(
        id: 1,
        type: 'movie',
        title: 'Batman',
        date: '2022-03-04',
        rating: 7.5,
        genreIds: [],
      ),
      SearchResult(
        id: 2,
        type: 'movie',
        title: 'Superman',
        date: '2025-07-11',
        rating: 8.7,
        genreIds: [],
      ),
      SearchResult(
        id: 3,
        type: 'movie',
        title: 'Joker',
        date: '2019-10-04',
        rating: 6.8,
        genreIds: [],
      ),
    ],
  );

  expect(state.maxRating, 8.7);
});

// 16. SearchState.decadeOptions
test('decadeOptions returns only decades available in results', () {
  const state = SearchState(
    results: [
      SearchResult(
        id: 1,
        type: 'movie',
        title: 'Batman',
        date: '2022-03-04',
        rating: 7.5,
        genreIds: [],
        year: 2022,
      ),
      SearchResult(
        id: 2,
        type: 'movie',
        title: 'Superman',
        date: '2015-07-11',
        rating: 8.0,
        genreIds: [],
        year: 2015,
      ),
    ],
  );

  expect(state.decadeOptions, contains(2020));
  expect(state.decadeOptions, contains(2010));
  expect(state.decadeOptions, contains(null));
});

// 17. searchApi getter
test('searchApi returns the injected API instance', () async {
  final fakeApi = FakeSearchApi();
  final cubit = SearchCubit(api: fakeApi);

  expect(cubit.searchApi, same(fakeApi));

  await cubit.close();
});
}
