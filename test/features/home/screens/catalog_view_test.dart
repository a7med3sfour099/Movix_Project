import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:movixapp/core/network/api_service.dart';
import 'package:movixapp/core/network/result.dart';
import 'package:movixapp/core/services/genres_service.dart';
import 'package:movixapp/features/home/cubit/catalog_filter_cubit.dart';
import 'package:movixapp/features/home/cubit/catalog_filter_state.dart';
import 'package:movixapp/features/home/screens/catalog_view.dart';
import 'package:movixapp/features/home/screens/media_grid_view.dart';
import 'package:movixapp/l10n/app_localizations.dart';

class MockApiService extends Mock implements ApiService {}

void main() {
  late GenresService genresService;

  setUp(() {
    genresService = GenresService.test(api: MockApiService());

    genresService.setGenresForTesting(
      movies: {28: 'Action', 12: 'Adventure', 35: 'Comedy'},
      tv: {18: 'Drama', 10759: 'Action & Adventure'},
    );
  });

  tearDown(() async {
    await genresService.close();
  });

  Widget createTestWidget({String type = 'movie'}) {
    return MaterialApp(
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: CatalogView(
        title: 'Explore Movies',
        type: type,
        genresService: genresService,
        bottomNavigationBar: const SizedBox.shrink(),
        pageFetcher: (_) async {
          return const Success((items: [], hasMore: false));
        },
      ),
    );
  }

  // Reads the Cubit from a widget inside MultiBlocProvider.
  CatalogFilterCubit getFilterCubit(WidgetTester tester) {
    final context = tester.element(find.byType(MediaGridView));
    return context.read<CatalogFilterCubit>();
  }

  group('CatalogView', () {
    testWidgets('displays title, filters and media grid', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      expect(find.text('Explore Movies'), findsOneWidget);
      expect(find.byType(MediaGridView), findsOneWidget);

      final context = tester.element(find.byType(CatalogView));
      final l10n = AppLocalizations.of(context)!;

      expect(find.text(l10n.allGenres), findsOneWidget);
      expect(find.text(l10n.sort), findsOneWidget);
      expect(find.text(l10n.arabic), findsOneWidget);
    });

    testWidgets('opens genre selection sheet', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      final context = tester.element(find.byType(CatalogView));
      final l10n = AppLocalizations.of(context)!;

      await tester.tap(find.text(l10n.allGenres));
      await tester.pumpAndSettle();

      expect(find.text(l10n.genres), findsOneWidget);
      expect(find.text('Action'), findsOneWidget);
      expect(find.text('Adventure'), findsOneWidget);
      expect(find.text('Comedy'), findsOneWidget);
      expect(find.text(l10n.apply), findsOneWidget);
    });

    testWidgets('applies selected genre', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      final context = tester.element(find.byType(CatalogView));
      final l10n = AppLocalizations.of(context)!;

      await tester.tap(find.text(l10n.allGenres));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Action'));
      await tester.pumpAndSettle();

      await tester.tap(find.text(l10n.apply));
      await tester.pumpAndSettle();

      final filter = getFilterCubit(tester);

      expect(filter.state.genreIds, {28});
      expect(find.text('Action'), findsOneWidget);
    });

    testWidgets('opens sort selection sheet', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      final context = tester.element(find.byType(CatalogView));
      final l10n = AppLocalizations.of(context)!;

      await tester.tap(find.text(l10n.sort));
      await tester.pumpAndSettle();

      expect(find.text(l10n.sortBy), findsOneWidget);
      expect(find.text(l10n.mostPopular), findsOneWidget);
      expect(find.text(l10n.topRated), findsOneWidget);
      expect(find.text(l10n.newest), findsOneWidget);
    });

    testWidgets('changes sort to newest', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      final context = tester.element(find.byType(CatalogView));
      final l10n = AppLocalizations.of(context)!;

      await tester.tap(find.text(l10n.sort));
      await tester.pumpAndSettle();

      await tester.tap(find.text(l10n.newest));
      await tester.pumpAndSettle();

      expect(getFilterCubit(tester).state.sort, CatalogSort.newest);
    });

    testWidgets('toggles Arabic-only filter', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      final context = tester.element(find.byType(CatalogView));
      final l10n = AppLocalizations.of(context)!;

      expect(getFilterCubit(tester).state.arabicOnly, isFalse);

      await tester.tap(find.text(l10n.arabic));
      await tester.pumpAndSettle();

      expect(getFilterCubit(tester).state.arabicOnly, isTrue);

      await tester.tap(find.text(l10n.arabic));
      await tester.pumpAndSettle();

      expect(getFilterCubit(tester).state.arabicOnly, isFalse);
    });

    testWidgets('uses TV genres for TV catalog', (tester) async {
      await tester.pumpWidget(createTestWidget(type: 'tv'));
      await tester.pumpAndSettle();

      final context = tester.element(find.byType(CatalogView));
      final l10n = AppLocalizations.of(context)!;

      await tester.tap(find.text(l10n.allGenres));
      await tester.pumpAndSettle();

      expect(find.text('Drama'), findsOneWidget);
      expect(find.text('Action & Adventure'), findsOneWidget);
      expect(find.text('Comedy'), findsNothing);
    });
  });
}
