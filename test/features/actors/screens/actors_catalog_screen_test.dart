import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:movixapp/core/bottom_bar_cubit.dart';
import 'package:movixapp/core/localization/locale_cubit.dart';
import 'package:movixapp/core/network/internet_cubit.dart';
import 'package:movixapp/core/network/result.dart';
import 'package:movixapp/features/actors/data/actor.dart';
import 'package:movixapp/features/actors/data/actor_sort.dart';
import 'package:movixapp/features/actors/data/actors_repository.dart';
import 'package:movixapp/features/actors/screens/actors_catalog_screen.dart';
import 'package:movixapp/features/actors/widgets/actor_card.dart';
import 'package:movixapp/features/actors/widgets/actors_grid_view.dart';
import 'package:movixapp/features/library/cubit/library_cubit.dart';
import 'package:movixapp/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MockFirebaseAuth extends Mock implements FirebaseAuth {}

class MockInternetCubit extends Mock implements InternetCubit {}

typedef PageRequest = ({String path, int page, ActorGender gender});

class FakeActorsRepository extends ActorsRepository {
  FakeActorsRepository(this.handler);

  final Future<Result<ActorsPage>> Function(
    String path,
    int page,
    ActorGender gender,
  )
  handler;

  final requests = <PageRequest>[];

  @override
  Future<Result<ActorsPage>> getPage(
    String path, {
    int page = 1,
    ActorGender gender = ActorGender.all,
    int minItems = 12,
  }) {
    requests.add((path: path, page: page, gender: gender));
    return handler(path, page, gender);
  }
}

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
  name: 'Emma Stone',
  department: 'Acting',
  gender: 1,
  popularity: 45,
  knownFor: ['La La Land'],
);

ActorsPage createPage({
  List<Actor> items = const [],
  bool hasMore = false,
  int nextPage = 2,
}) {
  return (items: items, hasMore: hasMore, nextPage: nextPage);
}

void main() {
  late MockFirebaseAuth mockAuth;
  late MockInternetCubit mockInternetCubit;
  late LibraryCubit libraryCubit;
  late LocaleCubit localeCubit;

  setUp(() async {
    mockAuth = MockFirebaseAuth();
    mockInternetCubit = MockInternetCubit();

    when(() => mockInternetCubit.state).thenReturn(const InternetState());
    when(
      () => mockInternetCubit.stream,
    ).thenAnswer((_) => const Stream.empty());

    libraryCubit = LibraryCubit(
      firebaseAuth: mockAuth,
      authStateChanges: const Stream.empty(),
    );

    SharedPreferences.setMockInitialValues({'language_code': 'en'});
    localeCubit = await LocaleCubit.create();
  });

  tearDown(() async {
    await libraryCubit.close();
    await localeCubit.close();
  });

  Widget createWidget(
    FakeActorsRepository repository, {
    ActorSort initialSort = ActorSort.popular,
  }) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<LocaleCubit>.value(value: localeCubit),
        BlocProvider<LibraryCubit>.value(value: libraryCubit),
        BlocProvider<InternetCubit>.value(value: mockInternetCubit),
        BlocProvider<BottomBarCubit>(create: (_) => BottomBarCubit()),
      ],
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: ActorsCatalogScreen(
          title: 'Explore Actors',
          initialSort: initialSort,
          repository: repository,
        ),
      ),
    );
  }

  AppLocalizations getL10n(WidgetTester tester) {
    return AppLocalizations.of(
      tester.element(find.byType(ActorsCatalogScreen)),
    )!;
  }

  group('ActorsCatalogScreen', () {
    testWidgets('displays loading skeleton while actors are loading', (
      tester,
    ) async {
      final completer = Completer<Result<ActorsPage>>();

      final repository = FakeActorsRepository(
        (path, page, gender) => completer.future,
      );

      await tester.pumpWidget(createWidget(repository));

      expect(find.byType(ActorsGridView), findsOneWidget);
      expect(find.text('Loading Actor Name'), findsWidgets);

      completer.complete(Success(createPage()));
      await tester.pumpAndSettle();
    });

    testWidgets('displays actors after successful loading', (tester) async {
      final repository = FakeActorsRepository(
        (path, page, gender) async =>
            Success(createPage(items: [testActor, secondActor])),
      );

      await tester.pumpWidget(createWidget(repository));
      await tester.pumpAndSettle();

      expect(find.text('Explore Actors'), findsOneWidget);
      expect(find.text('Tom Hanks'), findsOneWidget);
      expect(find.text('Emma Stone'), findsOneWidget);
      expect(find.byType(ActorCard), findsNWidgets(2));

      expect(repository.requests, hasLength(1));
      expect(repository.requests.first.page, 1);
      expect(repository.requests.first.gender, ActorGender.all);
    });

    testWidgets('displays empty state when no actors are returned', (
      tester,
    ) async {
      final repository = FakeActorsRepository(
        (path, page, gender) async => Success(createPage()),
      );

      await tester.pumpWidget(createWidget(repository));
      await tester.pumpAndSettle();

      final l10n = getL10n(tester);

      expect(find.text(l10n.noActorsFound), findsOneWidget);
      expect(find.byType(ActorCard), findsNothing);
    });

    testWidgets('displays error and retries loading', (tester) async {
      var calls = 0;

      final repository = FakeActorsRepository((path, page, gender) async {
        calls++;

        if (calls == 1) {
          throw Exception('Network error');
        }

        return Success(createPage(items: [testActor]));
      });

      await tester.pumpWidget(createWidget(repository));
      await tester.pumpAndSettle();

      final l10n = getL10n(tester);

      expect(find.text(l10n.genericError), findsOneWidget);
      expect(find.text(l10n.tryAgain), findsOneWidget);

      await tester.tap(find.text(l10n.tryAgain));
      await tester.pumpAndSettle();

      expect(calls, 2);
      expect(find.text('Tom Hanks'), findsOneWidget);
    });

    testWidgets('reloads actors when gender filter changes', (tester) async {
      final repository = FakeActorsRepository(
        (path, page, gender) async => Success(
          createPage(
            items: gender == ActorGender.female
                ? [secondActor]
                : [testActor, secondActor],
          ),
        ),
      );

      await tester.pumpWidget(createWidget(repository));
      await tester.pumpAndSettle();

      final l10n = getL10n(tester);

      await tester.tap(find.text(l10n.allActors).first);
      await tester.pumpAndSettle();

      await tester.tap(find.text(l10n.actresses));
      await tester.pumpAndSettle();

      expect(repository.requests, hasLength(2));
      expect(repository.requests.last.gender, ActorGender.female);
      expect(find.text('Emma Stone'), findsOneWidget);
    });

    testWidgets('reloads actors when sort option changes', (tester) async {
      final repository = FakeActorsRepository(
        (path, page, gender) async => Success(createPage(items: [testActor])),
      );

      await tester.pumpWidget(createWidget(repository));
      await tester.pumpAndSettle();

      final l10n = getL10n(tester);

      await tester.tap(find.text(l10n.filter));
      await tester.pumpAndSettle();

      await tester.tap(find.text(l10n.trendingToday));
      await tester.pumpAndSettle();

      expect(repository.requests, hasLength(2));
      expect(repository.requests.last.path, ActorSort.trendingDay.path);
      expect(find.text(l10n.trendingToday), findsOneWidget);
    });

    testWidgets('uses the provided initial sort', (tester) async {
      final repository = FakeActorsRepository(
        (path, page, gender) async => Success(createPage(items: [testActor])),
      );

      await tester.pumpWidget(
        createWidget(repository, initialSort: ActorSort.trendingWeek),
      );
      await tester.pumpAndSettle();

      final l10n = getL10n(tester);

      expect(repository.requests, hasLength(1));
      expect(repository.requests.first.path, ActorSort.trendingWeek.path);
      expect(find.text(l10n.trendingThisWeek), findsOneWidget);
    });
  });
}
