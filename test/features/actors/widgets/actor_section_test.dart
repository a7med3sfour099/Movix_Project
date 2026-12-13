import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:movixapp/features/actors/data/actor.dart';
import 'package:movixapp/features/actors/data/actors_repository.dart';
import 'package:movixapp/features/actors/data/person_details.dart';
import 'package:movixapp/core/network/result.dart';
import 'package:movixapp/core/network/app_exceptions.dart';
import 'package:movixapp/features/actors/widgets/actor_card.dart';
import 'package:movixapp/features/actors/widgets/actor_section.dart';
import 'package:movixapp/features/actors/widgets/actor_section_skeleton.dart';
import 'package:movixapp/l10n/app_localizations.dart';

class FakeActorsRepository extends ActorsRepository {
  FakeActorsRepository(this.handler);

  final Future<Result<ActorsPage>> Function() handler;

  int calls = 0;

  @override
  Future<Result<ActorsPage>> getPage(
    String path, {
    int page = 1,
    ActorGender gender = ActorGender.all,
    int minItems = 12,
  }) {
    calls++;
    return handler();
  }

  @override
  Future<Result<PersonDetails>> getPerson(int id) {
    throw UnimplementedError();
  }
}

void main() {
  const emptyPage = (items: <Actor>[], hasMore: false, nextPage: 1);

  const actor = Actor(
    id: 1,
    name: 'Tom Hanks',
    department: 'Acting',
    gender: 2,
    popularity: 8.7,
    knownFor: ['Forrest Gump'],
  );

  const populatedPage = (items: <Actor>[actor], hasMore: false, nextPage: 2);

  Widget createWidget({
    required ActorsRepository repository,
    VoidCallback? onSeeMore,
  }) {
    return MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: SingleChildScrollView(
          child: ActorSection(
            title: 'Popular Actors',
            path: '/popular',
            repository: repository,
            onSeeMore: onSeeMore,
          ),
        ),
      ),
    );
  }

  int repositoryCalls = 0;

  group('ActorSection', () {
    testWidgets('displays section title', (tester) async {
      final completer = Completer<Result<ActorsPage>>();

      final repository = FakeActorsRepository(() => completer.future);

      await tester.pumpWidget(createWidget(repository: repository));

      expect(find.text('Popular Actors'), findsOneWidget);

      completer.complete(const Success<ActorsPage>(emptyPage));
      await tester.pumpAndSettle();
    });

    testWidgets('displays loading skeleton initially', (tester) async {
      final completer = Completer<Result<ActorsPage>>();

      final repository = FakeActorsRepository(() => completer.future);

      await tester.pumpWidget(createWidget(repository: repository));

      expect(find.byType(ActorSectionSkeleton), findsOneWidget);

      completer.complete(const Success<ActorsPage>(emptyPage));
      await tester.pumpAndSettle();
    });

    testWidgets('calls onSeeMore when tapped', (tester) async {
      var tapped = false;

      final completer = Completer<Result<ActorsPage>>();

      final repository = FakeActorsRepository(() => completer.future);

      await tester.pumpWidget(
        createWidget(repository: repository, onSeeMore: () => tapped = true),
      );

      await tester.tap(find.text('See More'));

      expect(tapped, isTrue);

      completer.complete(const Success<ActorsPage>(emptyPage));
      await tester.pumpAndSettle();
    });

    testWidgets('displays empty state when no actors exist', (tester) async {
      final repository = FakeActorsRepository(
        () async => const Success<ActorsPage>(emptyPage),
      );

      await tester.pumpWidget(createWidget(repository: repository));

      await tester.pumpAndSettle();

      expect(find.text('Nothing here yet'), findsOneWidget);
    });

    testWidgets('displays actor cards when data exists', (tester) async {
      final repository = FakeActorsRepository(
        () async => const Success<ActorsPage>(populatedPage),
      );

      await tester.pumpWidget(createWidget(repository: repository));

      await tester.pumpAndSettle();

      expect(find.byType(ActorCard), findsOneWidget);
      expect(find.text('Tom Hanks'), findsOneWidget);
    });

    testWidgets('displays error and retry button on failure', (tester) async {
      final repository = FakeActorsRepository(
        () async => const Failure<ActorsPage>(UnknownException()),
      );

      await tester.pumpWidget(createWidget(repository: repository));

      await tester.pumpAndSettle();

      final context = tester.element(find.byType(ActorSection));
      final l10n = AppLocalizations.of(context)!;

      expect(find.text(l10n.unexpectedError), findsOneWidget);
      expect(find.text(l10n.tryAgain), findsOneWidget);
    });

    testWidgets('retries loading when Try again is tapped', (tester) async {
      final completer = Completer<Result<ActorsPage>>();

      final repository = FakeActorsRepository(() async {
        if (repositoryCalls == 0) {
          repositoryCalls++;
          return const Failure<ActorsPage>(UnknownException());
        }
        return completer.future;
      });

      await tester.pumpWidget(createWidget(repository: repository));

      await tester.pumpAndSettle();

      expect(find.text('Try again'), findsOneWidget);

      await tester.tap(find.text('Try again'));
      await tester.pump();

      expect(repositoryCalls, 1);
      expect(find.byType(ActorSectionSkeleton), findsOneWidget);

      completer.complete(const Success<ActorsPage>(emptyPage));
      await tester.pumpAndSettle();
    });
  });
}
