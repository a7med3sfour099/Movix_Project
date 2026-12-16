import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:movixapp/core/bottom_bar_cubit.dart';
import 'package:movixapp/core/localization/locale_cubit.dart';
import 'package:movixapp/core/network/app_exceptions.dart';
import 'package:movixapp/core/network/internet_cubit.dart';
import 'package:movixapp/core/network/result.dart';
import 'package:movixapp/features/actors/data/actors_repository.dart';
import 'package:movixapp/features/actors/data/person_details.dart';
import 'package:movixapp/features/actors/screens/actor_profile_screen.dart';
import 'package:movixapp/features/actors/widgets/actor_profile_skeleton.dart';
import 'package:movixapp/features/library/cubit/library_cubit.dart';
import 'package:movixapp/l10n/app_localizations.dart';

class MockFirebaseAuth extends Mock implements FirebaseAuth {}

class MockInternetCubit extends Mock implements InternetCubit {}

class FakeActorsRepository extends ActorsRepository {
  FakeActorsRepository(this.handler);

  final Future<Result<PersonDetails>> Function(int id) handler;
  int callCount = 0;

  @override
  Future<Result<PersonDetails>> getPerson(int id) {
    callCount++;
    return handler(id);
  }
}

const testPerson = PersonDetails(
  id: 10,
  name: 'Test Actor',
  birthday: '1990-01-01',
  deathday: null,
  birthplace: 'Cairo, Egypt',
  biography: 'Test actor biography.',
  image: null,
  popularity: 25,
  aliases: ['Actor Alias'],
  photos: [],
  movies: [],
  tvShows: [],
);

void main() {
  late MockFirebaseAuth mockAuth;
  late MockInternetCubit mockInternetCubit;
  late LibraryCubit libraryCubit;
  late BottomBarCubit bottomBarCubit;
  late LocaleCubit localeCubit;

  setUp(() async {
    SharedPreferences.setMockInitialValues({'language_code': 'en'});

    mockAuth = MockFirebaseAuth();
    mockInternetCubit = MockInternetCubit();

    libraryCubit = LibraryCubit(
      firebaseAuth: mockAuth,
      authStateChanges: const Stream.empty(),
    );

    bottomBarCubit = BottomBarCubit();

    when(() => mockInternetCubit.state).thenReturn(const InternetState());
    when(
      () => mockInternetCubit.stream,
    ).thenAnswer((_) => const Stream<InternetState>.empty());

    localeCubit = await LocaleCubit.create();
  });

  tearDown(() async {
    await localeCubit.close();
    await libraryCubit.close();
    await bottomBarCubit.close();
  });

  Widget createWidget(FakeActorsRepository repository) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<LocaleCubit>.value(value: localeCubit),
        BlocProvider<LibraryCubit>.value(value: libraryCubit),
        BlocProvider<InternetCubit>.value(value: mockInternetCubit),
        BlocProvider<BottomBarCubit>.value(value: bottomBarCubit),
      ],
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: ActorProfileScreen(id: 10, repository: repository),
      ),
    );
  }

  AppLocalizations getL10n(WidgetTester tester) {
    return AppLocalizations.of(
      tester.element(find.byType(ActorProfileScreen)),
    )!;
  }

  group('ActorProfileScreen', () {
    testWidgets('shows loading skeleton initially', (tester) async {
      final repository = FakeActorsRepository(
        (_) async => const Success<PersonDetails>(testPerson),
      );

      await tester.pumpWidget(createWidget(repository));

      expect(find.byType(ActorProfileSkeleton), findsOneWidget);

      await tester.pumpAndSettle();
    });

    testWidgets('renders actor information after successful loading', (
      tester,
    ) async {
      final repository = FakeActorsRepository(
        (_) async => const Success<PersonDetails>(testPerson),
      );

      await tester.pumpWidget(createWidget(repository));
      await tester.pumpAndSettle();

      expect(find.text('Test Actor'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Cairo, Egypt'),
        300,
        scrollable: find.byType(Scrollable).first,
      );

      expect(find.text('Cairo, Egypt'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Test actor biography.'),
        300,
        scrollable: find.byType(Scrollable).first,
      );

      expect(find.text('Test actor biography.'), findsOneWidget);
      expect(repository.callCount, 1);
    });

    testWidgets('shows error and retries loading', (tester) async {
      final repository = FakeActorsRepository(
        (_) async => const Failure<PersonDetails>(
          NetworkException(debugMessage: 'Network error'),
        ),
      );

      await tester.pumpWidget(createWidget(repository));
      await tester.pumpAndSettle();

      final l10n = getL10n(tester);

      expect(find.text(l10n.networkError), findsOneWidget);
      expect(find.text(l10n.tryAgain), findsOneWidget);

      await tester.tap(find.text(l10n.tryAgain));
      await tester.pumpAndSettle();

      expect(repository.callCount, 2);
    });

    testWidgets('switches to movies tab', (tester) async {
      final repository = FakeActorsRepository(
        (_) async => const Success<PersonDetails>(testPerson),
      );

      await tester.pumpWidget(createWidget(repository));
      await tester.pumpAndSettle();

      final l10n = getL10n(tester);

      await tester.scrollUntilVisible(
        find.text(l10n.movies),
        300,
        scrollable: find.byType(Scrollable).first,
      );

      await tester.tap(find.text(l10n.movies));
      await tester.pumpAndSettle();

      expect(find.text(l10n.noMoviesFound), findsOneWidget);
    });

    testWidgets('switches to TV shows tab', (tester) async {
      final repository = FakeActorsRepository(
        (_) async => const Success<PersonDetails>(testPerson),
      );

      await tester.pumpWidget(createWidget(repository));
      await tester.pumpAndSettle();

      final l10n = getL10n(tester);

      await tester.scrollUntilVisible(
        find.text(l10n.tvShows),
        300,
        scrollable: find.byType(Scrollable).first,
      );

      await tester.tap(find.text(l10n.tvShows));
      await tester.pumpAndSettle();

      expect(find.text(l10n.noTvShowsFound), findsOneWidget);
    });
  });
}
