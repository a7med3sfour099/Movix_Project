import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:movixapp/core/bottom_bar_cubit.dart';
import 'package:movixapp/core/localization/locale_cubit.dart';
import 'package:movixapp/core/network/app_exceptions.dart';
import 'package:movixapp/core/network/internet_cubit.dart';
import 'package:movixapp/core/network/result.dart';
import 'package:movixapp/features/details/cubit/media_details_cubit.dart';
import 'package:movixapp/features/details/data/cast_member.dart';
import 'package:movixapp/features/details/data/details_api.dart';
import 'package:movixapp/features/details/data/media_details.dart';
import 'package:movixapp/features/details/views/media_details_view.dart';
import 'package:movixapp/features/details/widgets/media_details_skeleton.dart';
import 'package:movixapp/features/library/cubit/library_cubit.dart';
import 'package:movixapp/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MockFirebaseAuth extends Mock implements FirebaseAuth {}

class MockInternetCubit extends Mock implements InternetCubit {}

class FakeDetailsApi extends DetailsApi {
  FakeDetailsApi(this.result);

  final Result<MediaDetails> result;
  int getCallCount = 0;

  @override
  Future<Result<MediaDetails>> getDetails(String type, int id) async {
    getCallCount++;
    return result;
  }
}

const _testDetails = MediaDetails(
  id: 42,
  type: 'movie',
  title: 'Inception',
  overview: 'A thief who steals corporate secrets through dream-sharing.',
  date: '2010-07-16',
  year: '2010',
  runtimeMinutes: 148,
  rating: '8.8',
  rawRating: 8.8,
  voteCount: 20000,
  certification: 'PG-13',
  language: 'English',
  genres: ['Action', 'Sci-Fi'],
  poster: null,
  backdrop: null,
  trailerKey: null,
  cast: [CastMember(id: 1, name: 'Leonardo DiCaprio', character: 'Cobb')],
  status: 'Released',
);

void main() {
  late MockFirebaseAuth mockAuth;
  late LibraryCubit libraryCubit;
  late MockInternetCubit mockInternetCubit;

  setUp(() {
    mockAuth = MockFirebaseAuth();

    libraryCubit = LibraryCubit(
      firebaseAuth: mockAuth,
      authStateChanges: const Stream.empty(),
    );

    mockInternetCubit = MockInternetCubit();

    when(() => mockInternetCubit.state).thenReturn(const InternetState());
    when(
      () => mockInternetCubit.stream,
    ).thenAnswer((_) => const Stream.empty());
  });

  tearDown(() async {
    await libraryCubit.close();
  });

  Future<Widget> createWidgetUnderTest(MediaDetailsCubit cubit) async {
    SharedPreferences.setMockInitialValues({'language_code': 'en'});

    final localeCubit = await LocaleCubit.create();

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
        home: MediaDetailsView(
          id: 42,
          type: 'movie',
          cubit: cubit,
          firebaseAuth: mockAuth,
        ),
      ),
    );
  }

  AppLocalizations getL10n(WidgetTester tester) {
    final context = tester.element(find.byType(MediaDetailsView));
    return AppLocalizations.of(context)!;
  }

  group('MediaDetailsView', () {
    testWidgets('renders loading skeleton when details are loading', (
      tester,
    ) async {
      final api = FakeDetailsApi(Success(_testDetails));
      final cubit = MediaDetailsCubit(type: 'movie', id: 42, api: api);

      await tester.pumpWidget(await createWidgetUnderTest(cubit));

      final l10n = getL10n(tester);

      expect(find.text(l10n.movieDetails), findsOneWidget);
      expect(find.byType(MediaDetailsSkeleton), findsOneWidget);

      await cubit.close();
    });

    testWidgets('renders details body when data is loaded successfully', (
      tester,
    ) async {
      final api = FakeDetailsApi(Success(_testDetails));
      final cubit = MediaDetailsCubit(type: 'movie', id: 42, api: api);

      await cubit.load();
      await tester.pumpWidget(await createWidgetUnderTest(cubit));
      await tester.pumpAndSettle();

      final l10n = getL10n(tester);

      expect(find.text('Inception'), findsOneWidget);
      expect(find.text(l10n.rateNow), findsOneWidget);
      expect(find.text(l10n.watchlist), findsOneWidget);

      await tester.scrollUntilVisible(find.text(l10n.overview), 50);

      expect(find.text(l10n.overview), findsOneWidget);
      expect(
        find.text(
          'A thief who steals corporate secrets through dream-sharing.',
        ),
        findsOneWidget,
      );

      await cubit.close();
    });

    testWidgets('renders error message and retries when action is tapped', (
      tester,
    ) async {
      final api = FakeDetailsApi(
        const Failure(NetworkException(debugMessage: 'network error')),
      );

      final cubit = MediaDetailsCubit(type: 'movie', id: 42, api: api);

      await cubit.load();
      await tester.pumpWidget(await createWidgetUnderTest(cubit));
      await tester.pumpAndSettle();

      final l10n = getL10n(tester);

      expect(find.text(l10n.networkError), findsOneWidget);
      expect(find.text(l10n.tryAgain), findsOneWidget);

      await tester.tap(find.text(l10n.tryAgain));
      await tester.pump();

      expect(api.getCallCount, 2);

      await cubit.close();
    });
  });
}
