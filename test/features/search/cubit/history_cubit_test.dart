
import 'package:flutter_test/flutter_test.dart';
import 'package:movixapp/features/search/cubit/history_cubit.dart';
import 'package:movixapp/features/search/data/search_history_database.dart';
import 'package:movixapp/features/search/data/search_result.dart';

class FakeSearchHistoryDatabase implements SearchHistoryDataSource {
  final List<String> searches = [];
  final List<SearchResult> viewed = [];

  @override
  Future<List<String>> getSearches() async => List.from(searches);

  @override
  Future<List<SearchResult>> getViewed() async => List.from(viewed);

  @override
  Future<void> addSearch(String text) async {
    searches.remove(text);
    searches.insert(0, text);
  }

  @override
  Future<void> addViewed(SearchResult result) async {
    viewed.removeWhere(
      (item) => item.type == result.type && item.id == result.id,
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

const searchResult1 = SearchResult(
  id: 1,
  type: 'movie',
  title: 'Movie One',
  date: '2024-01-01',
  year: 2024,
  rating: 8.5,
  genreIds: [28],
);

const searchResult2 = SearchResult(
  id: 2,
  type: 'tv',
  title: 'Show One',
  date: '2023-01-01',
  year: 2023,
  rating: 9.0,
  genreIds: [18],
);

void main() {
  group('HistoryCubit', () {
    test('starts with empty state', () async {
  final fakeDb = FakeSearchHistoryDatabase();
  final cubit = HistoryCubit(db: fakeDb);

  await cubit.load();

  expect(cubit.state.searches, isEmpty);
  expect(cubit.state.viewed, isEmpty);

  await cubit.close();
});
test('loads history successfully', () async {
  final fakeDb = FakeSearchHistoryDatabase()
    ..searches.addAll(['Batman', 'Superman'])
    ..viewed.addAll([searchResult1, searchResult2]);

  final cubit = HistoryCubit(db: fakeDb);

  await cubit.load();

  expect(cubit.state.searches, ['Batman', 'Superman']);
  expect(cubit.state.viewed, [searchResult1, searchResult2]);

  await cubit.close();
});
test('adds search successfully', () async {
  final fakeDb = FakeSearchHistoryDatabase();
  final cubit = HistoryCubit(db: fakeDb);

  await cubit.addSearch('Batman');

  expect(cubit.state.searches, ['Batman']);
  expect(fakeDb.searches, ['Batman']);

  await cubit.close();
});
test('trims search text before saving', () async {
  final fakeDb = FakeSearchHistoryDatabase();
  final cubit = HistoryCubit(db: fakeDb);

  await cubit.addSearch('  Batman  ');

  expect(cubit.state.searches, ['Batman']);
  expect(fakeDb.searches, ['Batman']);

  await cubit.close();
});
test('ignores empty search', () async {
  final fakeDb = FakeSearchHistoryDatabase();
  final cubit = HistoryCubit(db: fakeDb);

  await cubit.addSearch('   ');

  expect(cubit.state.searches, isEmpty);
  expect(fakeDb.searches, isEmpty);

  await cubit.close();
});
test('adds viewed result successfully', () async {
  final fakeDb = FakeSearchHistoryDatabase();
  final cubit = HistoryCubit(db: fakeDb);

  await cubit.addViewed(searchResult1);

  expect(cubit.state.viewed, [searchResult1]);
  expect(fakeDb.viewed, [searchResult1]);

  await cubit.close();
});
test('clears searches successfully', () async {
  final fakeDb = FakeSearchHistoryDatabase()
    ..searches.addAll(['Batman', 'Superman']);

  final cubit = HistoryCubit(db: fakeDb);

  await cubit.clearSearches();

  expect(cubit.state.searches, isEmpty);
  expect(fakeDb.searches, isEmpty);

  await cubit.close();
});
test('clears viewed successfully', () async {
  final fakeDb = FakeSearchHistoryDatabase()
    ..viewed.addAll([searchResult1, searchResult2]);

  final cubit = HistoryCubit(db: fakeDb);

  await cubit.clearViewed();

  expect(cubit.state.viewed, isEmpty);
  expect(fakeDb.viewed, isEmpty);

  await cubit.close();
});
test('moves duplicate search to the beginning', () async {
  final fakeDb = FakeSearchHistoryDatabase()
    ..searches.addAll(['Superman', 'Batman']);

  final cubit = HistoryCubit(db: fakeDb);

  await cubit.addSearch('Batman');

  expect(cubit.state.searches, ['Batman', 'Superman']);
  expect(fakeDb.searches, ['Batman', 'Superman']);

  await cubit.close();
});
test('moves duplicate viewed result to the beginning', () async {
  final fakeDb = FakeSearchHistoryDatabase()
    ..viewed.addAll([searchResult1, searchResult2]);

  final cubit = HistoryCubit(db: fakeDb);

  await cubit.addViewed(searchResult1);

  expect(cubit.state.viewed, [searchResult1, searchResult2]);
  expect(fakeDb.viewed, [searchResult1, searchResult2]);

  await cubit.close();
});
  });
}
