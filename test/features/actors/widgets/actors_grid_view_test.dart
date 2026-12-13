import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:movixapp/features/actors/cubit/actors_cubit.dart';
import 'package:movixapp/features/actors/data/actor.dart';
import 'package:movixapp/features/actors/data/actors_repository.dart';
import 'package:movixapp/features/actors/widgets/actor_card.dart';
import 'package:movixapp/features/actors/widgets/actors_grid_view.dart';
import 'package:movixapp/core/network/result.dart';
import 'package:movixapp/l10n/app_localizations.dart';

const testActor = Actor(
  id: 123,
  name: 'Tom Hanks',
  department: 'Acting',
  gender: 2,
  popularity: 50,
  knownFor: ['Forrest Gump'],
);

const secondActor = Actor(
  id: 456,
  name: 'Brad Pitt',
  department: 'Acting',
  gender: 2,
  popularity: 45,
  knownFor: ['Fight Club'],
);

ActorsPage createPage({
  List<Actor> items = const [],
  bool hasMore = false,
  int nextPage = 2,
}) {
  return (items: items, hasMore: hasMore, nextPage: nextPage);
}

Widget buildTestWidget(
  ActorsCubit cubit, {
  void Function(int actorId)? onActorTap,
}) {
  return MaterialApp(
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(
      body: SizedBox(
        height: 700,
        child: BlocProvider.value(
          value: cubit,
          child: ActorsGridView(onActorTap: onActorTap),
        ),
      ),
    ),
  );
}

void main() {
  group('ActorsGridView', () {
    testWidgets('displays skeleton while loading', (tester) async {
      final cubit = ActorsCubit(
        (page) async => Success<ActorsPage>(createPage()),
      );
      addTearDown(cubit.close);

      await tester.pumpWidget(buildTestWidget(cubit));

      expect(find.text('Loading Actor Name'), findsWidgets);
      final grid = tester.widget<GridView>(find.byType(GridView));

      final delegate = grid.childrenDelegate as SliverChildBuilderDelegate;

      expect(delegate.childCount, 4);
    });

    testWidgets('displays error message when loading fails', (tester) async {
      final cubit = ActorsCubit(
        (page) async => throw Exception('Network error'),
      );
      addTearDown(cubit.close);

      await cubit.load();

      await tester.pumpWidget(buildTestWidget(cubit));

      final context = tester.element(find.byType(ActorsGridView));
      final l10n = AppLocalizations.of(context)!;

      expect(find.text(l10n.genericError), findsOneWidget);
      expect(find.text(l10n.tryAgain), findsOneWidget);
    });

    testWidgets('retries loading when Try again is tapped', (tester) async {
      var calls = 0;

      final cubit = ActorsCubit((page) async {
        calls++;

        if (calls == 1) {
          throw Exception('Network error');
        }

        return Success<ActorsPage>(createPage(items: [testActor]));
      });
      addTearDown(cubit.close);

      await cubit.load();

      await tester.pumpWidget(buildTestWidget(cubit));

      expect(find.text('Try again'), findsOneWidget);

      await tester.tap(find.text('Try again'));
      await tester.pumpAndSettle();

      expect(calls, 2);
      expect(find.text('Tom Hanks'), findsOneWidget);
    });

    testWidgets('displays empty state when there are no actors', (
      tester,
    ) async {
      final cubit = ActorsCubit(
        (page) async => Success<ActorsPage>(createPage()),
      );
      addTearDown(cubit.close);

      await cubit.load();

      await tester.pumpWidget(buildTestWidget(cubit));

      final context = tester.element(find.byType(ActorsGridView));
      final l10n = AppLocalizations.of(context)!;

      expect(find.text(l10n.noActorsFound), findsOneWidget);
      expect(find.byType(ActorCard), findsNothing);
    });

    testWidgets('displays actors in the grid', (tester) async {
      final cubit = ActorsCubit(
        (page) async =>
            Success<ActorsPage>(createPage(items: [testActor, secondActor])),
      );
      addTearDown(cubit.close);

      await cubit.load();

      await tester.pumpWidget(buildTestWidget(cubit));

      expect(find.text('Tom Hanks'), findsOneWidget);
      expect(find.text('Brad Pitt'), findsOneWidget);
      expect(find.byType(ActorCard), findsNWidgets(2));
    });

    testWidgets('calls onActorTap with the correct actor ID', (tester) async {
      int? tappedActorId;

      final cubit = ActorsCubit(
        (page) async => Success<ActorsPage>(createPage(items: [testActor])),
      );
      addTearDown(cubit.close);

      await cubit.load();

      await tester.pumpWidget(
        buildTestWidget(cubit, onActorTap: (id) => tappedActorId = id),
      );

      await tester.tap(find.text('Tom Hanks'));

      expect(tappedActorId, 123);
    });

    testWidgets('displays skeleton items while loading more', (tester) async {
      final secondPageCompleter = Completer<Result<ActorsPage>>();

      final cubit = ActorsCubit((page) async {
        if (page == 1) {
          return Success<ActorsPage>(
            createPage(items: [testActor], hasMore: true),
          );
        }

        return secondPageCompleter.future;
      });
      addTearDown(cubit.close);

      await cubit.load();

      final loadMoreFuture = cubit.loadMore();

      await tester.pumpWidget(buildTestWidget(cubit));

      final grid = tester.widget<GridView>(find.byType(GridView));

      final delegate = grid.childrenDelegate as SliverChildBuilderDelegate;

      expect(delegate.childCount, 5);
      expect(find.text('Tom Hanks'), findsOneWidget);

      secondPageCompleter.complete(Success<ActorsPage>(createPage()));

      await loadMoreFuture;
      await tester.pumpAndSettle();
    });
  });
}
