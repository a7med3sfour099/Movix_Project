import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:movixapp/core/network/app_exceptions.dart';
import 'package:movixapp/core/network/result.dart';
import 'package:movixapp/features/search/data/search_api.dart';
import 'package:movixapp/features/search/data/search_filters.dart';
import 'package:movixapp/features/search/widgets/search_sheets.dart';
import 'package:movixapp/l10n/app_localizations.dart';

class _FakeSearchApi extends Fake implements SearchApiDataSource {
  Future<Result<List<String>>> Function(SearchType type)? onGenreNames;

  @override
  Future<Result<List<String>>> genreNames(SearchType type) {
    return onGenreNames?.call(type) ??
        Future.value(const Success(['Action', 'Comedy']));
  }
}

void main() {
  late AppLocalizations l10n;

  setUpAll(() async {
    l10n = await AppLocalizations.delegate.load(const Locale('en'));
  });
  Widget host(void Function(BuildContext) onOpen) {
    return MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('en'),
      home: Scaffold(
        body: Builder(
          builder: (context) => ElevatedButton(
            onPressed: () => onOpen(context),
            child: const Text('Open'),
          ),
        ),
      ),
    );
  }

  group('showFilterSheet', () {
    testWidgets('shows loading indicator while genres are fetching', (
      tester,
    ) async {
      final api = _FakeSearchApi();
      final completer = Completer<Result<List<String>>>();
      api.onGenreNames = (_) => completer.future;

      await tester.pumpWidget(
        host((context) {
          showFilterSheet(context, current: const SearchFilters(), api: api);
        }),
      );

      await tester.tap(find.text('Open'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      completer.complete(const Success(['Action']));
      await tester.pumpAndSettle();

      expect(find.text('Action'), findsOneWidget);
    });

    testWidgets('displays error state when loading genres fails', (
      tester,
    ) async {
      final api = _FakeSearchApi()
        ..onGenreNames = (_) async => const Failure(UnknownException());

      await tester.pumpWidget(
        host((context) {
          showFilterSheet(context, current: const SearchFilters(), api: api);
        }),
      );

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(find.text('Action'), findsNothing);
    });

    testWidgets('displays empty message when no genres are returned', (
      tester,
    ) async {
      final api = _FakeSearchApi()
        ..onGenreNames = (_) async => const Success([]);

      await tester.pumpWidget(
        host((context) {
          showFilterSheet(context, current: const SearchFilters(), api: api);
        }),
      );

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      expect(find.text(l10n.noGenresAvailable), findsOneWidget);
    });

    testWidgets(
      'updates type, genre, rating, decade and returns draft on Apply',
      (tester) async {
        final api = _FakeSearchApi();
        SearchFilters? applied;

        await tester.pumpWidget(
          host((context) async {
            applied = await showFilterSheet(
              context,
              current: const SearchFilters(),
              api: api,
            );
          }),
        );

        await tester.tap(find.text('Open'));
        await tester.pumpAndSettle();

        await tester.tap(find.text(l10n.movies));
        await tester.pumpAndSettle();

        await tester.tap(find.text('Action'));
        await tester.pumpAndSettle();

        final slider = tester.widget<Slider>(find.byType(Slider));
        slider.onChanged?.call(4.0);
        await tester.pumpAndSettle();

        expect(find.text('4.0+'), findsOneWidget);

        final targetDecade = searchDecades[1];
        await tester.ensureVisible(find.text(decadeLabel(targetDecade, l10n)));
        await tester.tap(find.text(decadeLabel(targetDecade, l10n)));
        await tester.pumpAndSettle();

        await tester.tap(find.text(l10n.apply));
        await tester.pumpAndSettle();

        expect(applied, isNotNull);
        expect(applied!.type, SearchType.movies);
        expect(applied!.genres, contains('Action'));
        expect(applied!.minRating, 8.0);
        expect(applied!.decade, targetDecade);
      },
    );

    testWidgets('reset clears active filters and close dismisses with null', (
      tester,
    ) async {
      final api = _FakeSearchApi();
      SearchFilters? applied = const SearchFilters(type: SearchType.tv);

      await tester.pumpWidget(
        host((context) async {
          applied = await showFilterSheet(
            context,
            current: const SearchFilters(
              type: SearchType.tv,
              genres: {'Comedy'},
              minRating: 7.0,
            ),
            api: api,
          );
        }),
      );

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      await tester.tap(find.text(l10n.reset));
      await tester.pumpAndSettle();

      expect(find.text(l10n.any), findsOneWidget);

      await tester.tap(find.byIcon(Icons.close));
      await tester.pumpAndSettle();

      expect(applied, isNull);
    });
  });

  group('showSortSheet', () {
    testWidgets(
      'selects sort option, toggles direction, and returns SortChoice on Apply',
      (tester) async {
        SortChoice? choice;
        final initialSort = SearchSort.values.first;
        final nextSort = SearchSort.values.last;

        await tester.pumpWidget(
          host((context) async {
            choice = await showSortSheet(
              context,
              sort: initialSort,
              ascending: false,
            );
          }),
        );

        await tester.tap(find.text('Open'));
        await tester.pumpAndSettle();

        expect(find.byIcon(Icons.arrow_downward), findsOneWidget);

        await tester.tap(find.byIcon(Icons.arrow_downward));
        await tester.pumpAndSettle();

        expect(find.byIcon(Icons.arrow_upward), findsOneWidget);

        await tester.tap(find.text(nextSort.label(l10n)));
        await tester.pumpAndSettle();

        await tester.tap(find.text(l10n.apply));
        await tester.pumpAndSettle();

        expect(choice, isNotNull);
        expect(choice!.sort, nextSort);
        expect(choice!.ascending, isTrue);
      },
    );

    testWidgets('dismisses with null when close icon is tapped', (
      tester,
    ) async {
      final initialSort = SearchSort.values.first;
      SortChoice? choice = SortChoice(initialSort, false);

      await tester.pumpWidget(
        host((context) async {
          choice = await showSortSheet(
            context,
            sort: initialSort,
            ascending: false,
          );
        }),
      );

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.close));
      await tester.pumpAndSettle();

      expect(choice, isNull);
    });
  });
}
