import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:movixapp/features/details/data/media_details.dart';
import 'package:movixapp/features/details/data/rating_database.dart';
import 'package:movixapp/features/details/widgets/media_action_bar.dart';
import 'package:movixapp/features/library/cubit/library_cubit.dart';
import 'package:movixapp/l10n/app_localizations.dart';

class MockFirebaseAuth extends Mock implements FirebaseAuth {}

const _details = MediaDetails(
  id: 21,
  type: 'movie',
  title: 'Action bar test',
  overview: '',
  date: '',
  year: '',
  runtimeMinutes: 0,
  rating: '',
  rawRating: 0,
  voteCount: 0,
  certification: '',
  language: '',
  genres: [],
  poster: null,
  backdrop: null,
  trailerKey: null,
  cast: [],
  status: '',
);

void main() {
  testWidgets('renders the four media actions', (tester) async {
    final auth = MockFirebaseAuth();
    final cubit = LibraryCubit(
      firebaseAuth: auth,
      authStateChanges: const Stream.empty(),
    );

    await tester.pumpWidget(
      BlocProvider.value(
        value: cubit,
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: Center(
              child: MediaActionBar(
                details: _details,
                firebaseAuth: auth,
                ratingDatabase: RatingDatabase(),
              ),
            ),
          ),
        ),
      ),
    );
    final context = tester.element(find.byType(MediaActionBar));
    final l10n = AppLocalizations.of(context)!;

    expect(find.text(l10n.rateNow), findsOneWidget);
    expect(find.text(l10n.watchlist), findsOneWidget);
    expect(find.text(l10n.favorite), findsOneWidget);
    expect(find.text(l10n.watched), findsOneWidget);

    await cubit.close();
  });
}
