import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:movixapp/core/data/media_repository.dart';

import 'package:movixapp/core/network/app_exceptions.dart';
import 'package:movixapp/core/network/result.dart';
import 'package:movixapp/features/home/cubit/media_grid_cubit.dart';
import 'package:movixapp/features/home/data/media_item.dart';
import 'package:movixapp/features/home/screens/media_grid_view.dart';
import 'package:movixapp/features/home/widgets/media_card.dart';
import 'package:movixapp/features/home/widgets/media_grid_skeleton.dart';
import 'package:movixapp/l10n/app_localizations.dart';

void main() {
  late MediaGridCubit cubit;

  final item = MediaItem(
    id: 1,
    title: 'Test Movie',
    year: '2026',
    date: '2026-01-01',
    type: 'movie',
    rating: '8.0',
  );

  Widget buildView({
    required MediaGridCubit cubit,
    String? emptyMessage,
    bool upcoming = false,
  }) {
    return MaterialApp(
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: BlocProvider.value(
          value: cubit,
          child: MediaGridView(emptyMessage: emptyMessage, upcoming: upcoming),
        ),
      ),
    );
  }

  tearDown(() async {
    await cubit.close();
  });

  group('MediaGridView', () {
    testWidgets('displays loading skeleton initially', (tester) async {
      final completer = Completer<Result<PageResult>>();

      cubit = MediaGridCubit((page) => completer.future);

      await tester.pumpWidget(buildView(cubit: cubit));

      expect(find.byType(MediaGridSkeleton), findsOneWidget);

      final loading = cubit.load();
      await tester.pump();

      expect(find.byType(MediaGridSkeleton), findsOneWidget);

      completer.complete(Success((items: <MediaItem>[], hasMore: false)));

      await loading;
      await tester.pumpAndSettle();
    });

    testWidgets('displays localized error and retries initial load', (
      tester,
    ) async {
      var calls = 0;

      cubit = MediaGridCubit((page) async {
        calls++;

        if (calls == 1) {
          return const Failure(NetworkException());
        }

        return Success((items: <MediaItem>[], hasMore: false));
      });

      await cubit.load();
      await tester.pumpWidget(buildView(cubit: cubit));
      await tester.pumpAndSettle();

      final context = tester.element(find.byType(MediaGridView));
      final l10n = AppLocalizations.of(context)!;

      expect(find.text(l10n.networkError), findsOneWidget);
      expect(find.text(l10n.tryAgain), findsOneWidget);

      await tester.tap(find.text(l10n.tryAgain));
      await tester.pumpAndSettle();

      expect(calls, 2);
      expect(find.byType(MediaGridSkeleton), findsNothing);
      expect(find.text(l10n.nothingHereYet), findsOneWidget);
    });

    testWidgets('displays custom empty message', (tester) async {
      cubit = MediaGridCubit(
        (page) async => Success((items: <MediaItem>[], hasMore: false)),
      );

      await cubit.load();

      await tester.pumpWidget(
        buildView(cubit: cubit, emptyMessage: 'No movies available'),
      );

      expect(find.text('No movies available'), findsOneWidget);
    });

    testWidgets('displays localized empty message by default', (tester) async {
      cubit = MediaGridCubit(
        (page) async => Success((items: <MediaItem>[], hasMore: false)),
      );

      await cubit.load();
      await tester.pumpWidget(buildView(cubit: cubit));

      final context = tester.element(find.byType(MediaGridView));
      final l10n = AppLocalizations.of(context)!;

      expect(find.text(l10n.nothingHereYet), findsOneWidget);
    });

    testWidgets('displays no results message when search has no matches', (
      tester,
    ) async {
      cubit = MediaGridCubit(
        (page) async => Success((items: [item], hasMore: false)),
      );

      await cubit.load();
      cubit.submitQuery('Unknown Movie');

      await tester.pumpWidget(buildView(cubit: cubit));

      final context = tester.element(find.byType(MediaGridView));
      final l10n = AppLocalizations.of(context)!;

      expect(find.text(l10n.noResultsFor('Unknown Movie')), findsOneWidget);
    });

    testWidgets('displays media cards when items are available', (
      tester,
    ) async {
      cubit = MediaGridCubit(
        (page) async => Success((items: [item], hasMore: false)),
      );

      await cubit.load();
      await tester.pumpWidget(buildView(cubit: cubit));

      expect(find.byType(MediaCard), findsOneWidget);
      expect(find.text('Test Movie'), findsOneWidget);
    });

    testWidgets('passes upcoming flag to media cards', (tester) async {
      cubit = MediaGridCubit(
        (page) async => Success((items: [item], hasMore: false)),
      );

      await cubit.load();

      await tester.pumpWidget(buildView(cubit: cubit, upcoming: true));

      final card = tester.widget<MediaCard>(find.byType(MediaCard));

      expect(card.upcoming, isTrue);
    });
  });
}
