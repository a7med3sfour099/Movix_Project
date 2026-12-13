import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:mocktail/mocktail.dart';

import 'package:movixapp/features/home/data/media_item.dart';
import 'package:movixapp/features/home/data/movie_details.dart';
import 'package:movixapp/features/home/widgets/hero_action_buttons.dart';
import 'package:movixapp/features/library/cubit/library_cubit.dart';
import 'package:movixapp/features/library/cubit/library_state.dart';
import 'package:movixapp/features/Errors/guest_mode_error_view.dart';
import 'package:movixapp/l10n/app_localizations.dart';

class MockLibraryCubit extends Mock implements LibraryCubit {}

class FakeMediaItem extends Fake implements MediaItem {}

void main() {
  setUpAll(() {
    registerFallbackValue(FakeMediaItem());
  });

  late MockLibraryCubit cubit;

  final movie = Movie(
    id: 123,
    title: 'Test Movie',
    story: 'Test story',
    year: '2026',
    runtimeMinutes: 130,
    genre: 'Action',
    rating: '8.0',
  );

  setUp(() {
    cubit = MockLibraryCubit();

    when(() => cubit.state).thenReturn(const LibraryState());

    when(
      () => cubit.stream,
    ).thenAnswer((_) => const Stream<LibraryState>.empty());

    when(() => cubit.isInWatchlist(any(), any())).thenReturn(false);
  });

  Widget createWidget({bool isGuest = false}) {
    return MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: Center(
          child: SizedBox(
            width: 360,
            child: BlocProvider<LibraryCubit>.value(
              value: cubit,
              child: HeroActionButtons(movie: movie, isGuest: isGuest),
            ),
          ),
        ),
      ),
    );
  }

  group('HeroActionButtons', () {
    testWidgets('displays trailer and bookmark buttons', (tester) async {
      await tester.pumpWidget(createWidget());

      expect(find.text('Watch Trailer'), findsOneWidget);
      expect(find.byIcon(Symbols.play_arrow), findsOneWidget);
      expect(find.byIcon(Symbols.bookmark), findsOneWidget);
    });

    testWidgets('adds movie to watchlist when bookmark is tapped', (
      tester,
    ) async {
      when(() => cubit.toggleWatchlist(any())).thenReturn(true);

      await tester.pumpWidget(createWidget());

      await tester.tap(find.byIcon(Symbols.bookmark));
      await tester.pump();

      verify(() => cubit.toggleWatchlist(any())).called(1);
    });

    testWidgets('shows confirmation dialog when movie is already saved', (
      tester,
    ) async {
      when(() => cubit.isInWatchlist(movie.id, 'movie')).thenReturn(true);

      await tester.pumpWidget(createWidget());

      await tester.tap(find.byIcon(Symbols.bookmark));
      await tester.pumpAndSettle();

      expect(find.text('Remove from watchlist?'), findsOneWidget);
      expect(find.text('Remove'), findsOneWidget);
    });

    testWidgets('removes movie after confirming removal', (tester) async {
      when(() => cubit.isInWatchlist(movie.id, 'movie')).thenReturn(true);

      await tester.pumpWidget(createWidget());

      await tester.tap(find.byIcon(Symbols.bookmark));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Remove'));
      await tester.pumpAndSettle();

      verify(() => cubit.removeFromWatchlist(any())).called(1);
    });

    testWidgets('redirects guest to login required screen', (tester) async {
      await tester.pumpWidget(createWidget(isGuest: true));

      await tester.tap(find.byIcon(Symbols.bookmark));
      await tester.pumpAndSettle();

      expect(find.byType(GuestModeErrorView), findsOneWidget);
    });
  });
}
