import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:movixapp/features/details/data/media_details.dart';
import 'package:movixapp/features/details/data/rating_database.dart';
import 'package:movixapp/features/details/widgets/media_action_bar.dart';
import 'package:movixapp/features/library/cubit/library_cubit.dart';

class MockFirebaseAuth extends Mock implements FirebaseAuth {}

const _details = MediaDetails(
  id: 21,
  type: 'movie',
  title: 'Action bar test',
  overview: '',
  date: '',
  year: '',
  runtime: '',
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
    expect(find.text('Rate Now'), findsOneWidget);
    expect(find.text('Watchlist'), findsOneWidget);
    expect(find.text('Favorite'), findsOneWidget);
    expect(find.text('Watched'), findsOneWidget);

    await cubit.close();
  });
}
