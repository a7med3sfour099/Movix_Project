import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:movixapp/core/bottom_bar_cubit.dart';
import 'package:movixapp/core/network/internet_cubit.dart';
import 'package:movixapp/features/details/cubit/media_details_cubit.dart';
import 'package:movixapp/features/details/cubit/media_details_state.dart';
import 'package:movixapp/features/details/data/cast_member.dart';
import 'package:movixapp/features/details/data/details_api.dart';
import 'package:movixapp/features/details/data/media_details.dart';
import 'package:movixapp/features/details/views/media_details_view.dart';
import 'package:movixapp/features/library/cubit/library_cubit.dart';

class MockFirebaseAuth extends Mock implements FirebaseAuth {}

class MockInternetCubit extends Mock implements InternetCubit {}

class FakeDetailsApi extends DetailsApi {
  FakeDetailsApi(this.result, {this.error});

  final MediaDetails result;
  final Object? error;
  int getCallCount = 0;

  @override
  Future<MediaDetails> getDetails(String type, int id) async {
    getCallCount++;
    if (error != null) throw error!;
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
  runtime: '2h 28m',
  rating: '8.8',
  rawRating: 8.8,
  voteCount: 20000,
  certification: 'PG-13',
  language: 'English',
  genres: ['Action', 'Sci-Fi'],
  poster: null,
  backdrop: null,
  trailerKey: null,
  cast: [
    CastMember(id: 1, name: 'Leonardo DiCaprio', character: 'Cobb'),
  ],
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
    when(() => mockInternetCubit.stream).thenAnswer((_) => const Stream.empty());
  });

  tearDown(() async {
    await libraryCubit.close();
  });

  Widget createWidgetUnderTest(MediaDetailsCubit cubit) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<LibraryCubit>.value(value: libraryCubit),
        BlocProvider<InternetCubit>.value(value: mockInternetCubit),
        BlocProvider<BottomBarCubit>(create: (_) => BottomBarCubit()),
      ],
      child: MaterialApp(
        home: MediaDetailsView(
          id: 42,
          type: 'movie',
          cubit: cubit,
          firebaseAuth: mockAuth,
        ),
      ),
    );
  }

  group('MediaDetailsView', () {
    testWidgets('renders loading state when details are loading', (tester) async {
      final api = FakeDetailsApi(_testDetails);
      final cubit = MediaDetailsCubit(type: 'movie', id: 42, api: api);

      await tester.pumpWidget(createWidgetUnderTest(cubit));

      expect(find.text('Movie Details'), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      await cubit.close();
    });

    testWidgets('renders details body when data is loaded successfully', (tester) async {
      final api = FakeDetailsApi(_testDetails);
      final cubit = MediaDetailsCubit(type: 'movie', id: 42, api: api);

      await cubit.load();
      await tester.pumpWidget(createWidgetUnderTest(cubit));
      await tester.pumpAndSettle();

      expect(find.text('Inception'), findsOneWidget);
      expect(find.text('Rate Now'), findsOneWidget);
      expect(find.text('Watchlist'), findsOneWidget);

      await tester.scrollUntilVisible(find.text('Overview'), 50);
      expect(find.text('Overview'), findsOneWidget);
      expect(find.text('A thief who steals corporate secrets through dream-sharing.'), findsOneWidget);

      await cubit.close();
    });

    testWidgets('renders error message and retries when action is tapped', (tester) async {
      final api = FakeDetailsApi(_testDetails, error: Exception('network error'));
      final cubit = MediaDetailsCubit(type: 'movie', id: 42, api: api);

      await cubit.load();
      await tester.pumpWidget(createWidgetUnderTest(cubit));
      await tester.pumpAndSettle();

      expect(find.text('Something went wrong, try again'), findsOneWidget);
      expect(find.text('Try again'), findsOneWidget);

      await tester.tap(find.text('Try again'));
      await tester.pump();

      expect(api.getCallCount, 2);

      await cubit.close();
    });

    testWidgets('switches between About and Cast tabs', (tester) async {
      final api = FakeDetailsApi(_testDetails);
      final cubit = MediaDetailsCubit(type: 'movie', id: 42, api: api);

      await cubit.load();
      await tester.pumpWidget(createWidgetUnderTest(cubit));
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(find.text('Cast'), 50);
      expect(find.text('Leonardo DiCaprio'), findsNothing);

      await tester.tap(find.text('Cast'));
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(find.text('Leonardo DiCaprio'), 50);
      expect(find.text('Leonardo DiCaprio'), findsOneWidget);
      expect(find.text('Cobb'), findsOneWidget);

      await cubit.close();
    });
  });
}
