import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:movixapp/features/actors/data/person_details.dart';
import 'package:movixapp/features/actors/widgets/actor_about_tab.dart';
import 'package:movixapp/l10n/app_localizations.dart';

void main() {
  const testPerson = PersonDetails(
    id: 1,
    name: 'Tom Hanks',
    birthday: '1956-07-09',
    deathday: null,
    birthplace: 'Concord, California',
    biography: 'An American actor and filmmaker.',
    image: null,
    popularity: 50,
    aliases: ['Tom Hanks', 'Thomas Hanks'],
    photos: [],
    movies: [],
    tvShows: [],
  );

  Widget buildTestWidget(PersonDetails person) {
    return MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: SingleChildScrollView(child: ActorAboutTab(person: person)),
      ),
    );
  }

  group('ActorAboutTab', () {
    testWidgets('displays biography section and content', (tester) async {
      await tester.pumpWidget(buildTestWidget(testPerson));

      expect(find.text('Biography'), findsOneWidget);
      expect(find.text('An American actor and filmmaker.'), findsOneWidget);
    });

    testWidgets('displays fallback when biography is empty', (tester) async {
      const person = PersonDetails(
        id: 2,
        name: 'Unknown Actor',
        birthday: null,
        deathday: null,
        birthplace: '',
        biography: '',
        image: null,
        popularity: 0,
        aliases: [],
        photos: [],
        movies: [],
        tvShows: [],
      );

      await tester.pumpWidget(buildTestWidget(person));

      expect(find.text('No biography available yet.'), findsOneWidget);
    });

    testWidgets('displays aliases when available', (tester) async {
      await tester.pumpWidget(buildTestWidget(testPerson));

      expect(find.text('Known Aliases'), findsOneWidget);
      expect(find.text('Tom Hanks'), findsOneWidget);
      expect(find.text('Thomas Hanks'), findsOneWidget);
    });

    testWidgets('hides aliases section when aliases are empty', (tester) async {
      const person = PersonDetails(
        id: 3,
        name: 'Unknown Actor',
        birthday: null,
        deathday: null,
        birthplace: '',
        biography: 'Biography text.',
        image: null,
        popularity: 0,
        aliases: [],
        photos: [],
        movies: [],
        tvShows: [],
      );

      await tester.pumpWidget(buildTestWidget(person));

      expect(find.text('Known Aliases'), findsNothing);
    });

    testWidgets('displays photo gallery when photos exist', (tester) async {
      const person = PersonDetails(
        id: 4,
        name: 'Tom Hanks',
        birthday: null,
        deathday: null,
        birthplace: '',
        biography: 'Biography text.',
        image: null,
        popularity: 0,
        aliases: [],
        photos: ['https://example.com/photo.jpg'],
        movies: [],
        tvShows: [],
      );

      await tester.pumpWidget(buildTestWidget(person));

      expect(find.text('Photos Gallery'), findsOneWidget);
      expect(find.textContaining('View all 1 photos'), findsOneWidget);
    });

    testWidgets('hides photo gallery when photos are empty', (tester) async {
      await tester.pumpWidget(buildTestWidget(testPerson));

      expect(find.text('Photos Gallery'), findsNothing);
    });
  });
}
