import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:movixapp/core/localization/locale_cubit.dart';
import 'package:movixapp/core/network/app_exceptions.dart';
import 'package:movixapp/core/network/result.dart';
import 'package:movixapp/features/search/data/search_api.dart';
import 'package:movixapp/features/search/data/search_filters.dart';
import 'package:movixapp/features/search/data/search_history_database.dart';
import 'package:movixapp/features/search/data/search_result.dart';
import 'package:movixapp/features/search/screens/search_screen.dart';
import 'package:movixapp/l10n/app_localizations.dart';

class MockLocaleCubit extends Mock implements LocaleCubit {}

class FakeSearchApi implements SearchApiDataSource {
  int searchCalls = 0;
  int discoverCalls = 0;

  String? lastQuery;
  SearchType? lastType;
  SearchFilters? lastFilters;

  List<SearchResult> results = [];

  Future<Result<List<SearchResult>>> Function(String query, SearchType type)?
  onSearch;

  Future<Result<List<SearchResult>>> Function(SearchFilters filters)?
  onDiscover;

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

    if (onSearch != null) {
      return onSearch!(query, type);
    }

    return Success(results);
  }

  @override
  Future<Result<List<SearchResult>>> discover(
    SearchFilters filters, {
    int maxPages = 5,
    CancelToken? cancelToken,
  }) async {
    discoverCalls++;
    lastFilters = filters;

    if (onDiscover != null) {
      return onDiscover!(filters);
    }

    return Success(results);
  }

  @override
  Future<Result<List<String>>> genreNames(SearchType type) async {
    return const Success(['Action', 'Comedy', 'Drama']);
  }
}

class FakeSearchHistoryDatabase implements SearchHistoryDataSource {
  final List<String> searches = [];
  final List<SearchResult> viewed = [];

  @override
  Future<List<String>> getSearches() async => List.of(searches);

  @override
  Future<List<SearchResult>> getViewed() async => List.of(viewed);

  @override
  Future<void> addSearch(String text) async {
    searches.remove(text);
    searches.insert(0, text);
  }

  @override
  Future<void> addViewed(SearchResult result) async {
    viewed.removeWhere(
      (item) => item.id == result.id && item.type == result.type,
    );
    viewed.insert(0, result);
  }

  @override
  Future<void> clearSearches() async {
    searches.clear();
  }

  @override
  Future<void> clearViewed() async {
    viewed.clear();
  }
}

const testMovie = SearchResult(
  id: 1,
  type: 'movie',
  title: 'Batman',
  date: '2022-03-04',
  year: 2022,
  rating: 8.5,
  genreIds: [28],
);

void main() {
  late FakeSearchApi searchApi;
  late FakeSearchHistoryDatabase historyDatabase;
  late MockLocaleCubit localeCubit;

  setUp(() {
    searchApi = FakeSearchApi();
    historyDatabase = FakeSearchHistoryDatabase();
    localeCubit = MockLocaleCubit();

    when(() => localeCubit.state).thenReturn(const Locale('en'));
  });

  Widget createTestWidget({String initialQuery = ''}) {
    return BlocProvider<LocaleCubit>.value(
      value: localeCubit,
      child: MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: SearchScreen(
          initialQuery: initialQuery,
          searchApi: searchApi,
          historyDatabase: historyDatabase,
          bottomNavigationBar: const SizedBox.shrink(),
        ),
      ),
    );
  }

  AppLocalizations l10n(WidgetTester tester) {
    final context = tester.element(find.byType(SearchScreen));
    return AppLocalizations.of(context)!;
  }

  Future<void> submitSearch(WidgetTester tester, String query) async {
    final textField = tester.widget<TextField>(find.byType(TextField).first);

    textField.onSubmitted!(query);
    await tester.pumpAndSettle();
  }

  group('SearchScreen', () {
    testWidgets('displays search screen and empty history state', (
      tester,
    ) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      final strings = l10n(tester);

      expect(find.text(strings.search), findsOneWidget);
      expect(find.text(strings.searchEmptyHint), findsOneWidget);
      expect(find.byType(TextField), findsOneWidget);
    });

    testWidgets('searches when user submits a query', (tester) async {
      searchApi.results = [testMovie];

      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      await submitSearch(tester, 'Batman');

      expect(searchApi.searchCalls, 1);
      expect(searchApi.lastQuery, 'Batman');
      expect(find.text('Batman'), findsWidgets);
    });

    testWidgets('shows no results message when search returns empty list', (
      tester,
    ) async {
      searchApi.results = [];

      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      await submitSearch(tester, 'Unknown Movie');

      expect(searchApi.searchCalls, 1);
      expect(find.text(l10n(tester).noSearchResults), findsOneWidget);
    });

    testWidgets('shows error and retries failed search', (tester) async {
      var shouldFail = true;

      searchApi.onSearch = (query, type) async {
        if (shouldFail) {
          return const Failure(UnknownException());
        }

        return const Success([testMovie]);
      };

      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      await submitSearch(tester, 'Batman');

      expect(find.text(l10n(tester).tryAgain), findsOneWidget);
      expect(searchApi.searchCalls, 1);

      shouldFail = false;

      await tester.tap(find.text(l10n(tester).tryAgain));
      await tester.pumpAndSettle();

      expect(searchApi.searchCalls, 2);
      expect(find.text('Batman'), findsOneWidget);
    });

    testWidgets('loads initial query when screen opens', (tester) async {
      searchApi.results = [testMovie];

      await tester.pumpWidget(createTestWidget(initialQuery: 'Batman'));
      await tester.pumpAndSettle();

      expect(searchApi.searchCalls, 1);
      expect(searchApi.lastQuery, 'Batman');
      final searchField = tester.widget<TextField>(
        find.byType(TextField).first,
      );
      expect(searchField.controller?.text, 'Batman');
    });

    testWidgets('loads and displays search history', (tester) async {
      historyDatabase.searches.addAll(['Batman', 'Superman']);

      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      expect(find.text(l10n(tester).searchHistory), findsOneWidget);
      expect(find.text('Batman'), findsOneWidget);
      expect(find.text('Superman'), findsOneWidget);
    });

    testWidgets('uses a history item to perform a search', (tester) async {
      historyDatabase.searches.add('Batman');
      searchApi.results = [testMovie];

      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      await tester.tap(find.text('Batman'));
      await tester.pumpAndSettle();

      expect(searchApi.searchCalls, 1);
      expect(searchApi.lastQuery, 'Batman');
      final searchField = tester.widget<TextField>(
        find.byType(TextField).first,
      );
      expect(searchField.controller?.text, 'Batman');
    });

    testWidgets('opens filter sheet and applies filters', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      final strings = l10n(tester);

      await tester.tap(find.text(strings.filter));
      await tester.pumpAndSettle();

      expect(find.text(strings.filters), findsOneWidget);
      expect(find.text('Action'), findsOneWidget);

      await tester.tap(find.text(strings.movies));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Action'));
      await tester.pumpAndSettle();

      await tester.tap(find.text(strings.apply));
      await tester.pumpAndSettle();

      expect(searchApi.discoverCalls, 1);
      expect(searchApi.lastFilters?.type, SearchType.movies);
      expect(searchApi.lastFilters?.genres, contains('Action'));
    });

    testWidgets('opens sort sheet and applies sorting', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      final strings = l10n(tester);

      await tester.tap(find.textContaining(strings.sort));
      await tester.pumpAndSettle();

      expect(find.text(strings.sortBy), findsOneWidget);

      await tester.tap(find.text(strings.sortTitle));
      await tester.pumpAndSettle();

      await tester.tap(find.text(strings.apply));
      await tester.pumpAndSettle();

      expect(find.textContaining(strings.sortTitle), findsOneWidget);
    });

    testWidgets('toggles Arabic-only filter and discovers results', (
      tester,
    ) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      final strings = l10n(tester);

      await tester.tap(find.text(strings.arabicOnly));
      await tester.pumpAndSettle();

      expect(searchApi.discoverCalls, 1);
      expect(searchApi.lastFilters?.arabicOnly, isTrue);
    });
  });
}
