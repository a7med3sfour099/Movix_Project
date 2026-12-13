
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:movixapp/core/constants/app_colors.dart';
import 'package:movixapp/features/actors/data/person_details.dart';
import 'package:movixapp/features/actors/widgets/actor_hero.dart';
import 'package:movixapp/l10n/app_localizations.dart';

void main() {
  PersonDetails createPerson({
    String name = 'Tom Hanks',
    String? image,
    double popularity = 8.7,
  }) {
    return PersonDetails(
      id: 1,
      name: name,
      birthday: null,
      deathday: null,
      birthplace: 'Concord, California',
      biography: 'Test biography',
      image: image,
      popularity: popularity,
      aliases: const [],
      photos: const [],
      movies: const [],
      tvShows: const [],
    );
  }

  Widget createWidget(
    PersonDetails person, {
    ThemeMode themeMode = ThemeMode.dark,
  }) {
    return MaterialApp(
      theme: ThemeData.light(),
      darkTheme: ThemeData.dark(),
      themeMode: themeMode,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: ActorHero(person: person)),
    );
  }

  group('ActorHero', () {
    testWidgets('renders successfully', (tester) async {
      await tester.pumpWidget(createWidget(createPerson()));

      expect(find.byType(ActorHero), findsOneWidget);
    });

    testWidgets('displays the actor name', (tester) async {
      await tester.pumpWidget(createWidget(createPerson(name: 'Tom Hanks')));

      expect(find.text('Tom Hanks'), findsOneWidget);
    });

    testWidgets('displays formatted popularity', (tester) async {
      await tester.pumpWidget(createWidget(createPerson(popularity: 8.7)));

      expect(find.text('Popularity 8.7'), findsOneWidget);
    });

    testWidgets('uses the expected hero height', (tester) async {
      await tester.pumpWidget(createWidget(createPerson()));

      final heroSize = tester.getSize(find.byType(ActorHero));

      expect(heroSize.height, 440);
    });

    testWidgets('displays dark fallback background when image is null', (
      tester,
    ) async {
      await tester.pumpWidget(
        createWidget(createPerson(image: null), themeMode: ThemeMode.dark),
      );

      expect(find.byType(Image), findsNothing);

      expect(
        find.byWidgetPredicate(
          (widget) =>
              widget is ColoredBox && widget.color == AppColors.quaternary,
        ),
        findsOneWidget,
      );
    });

    testWidgets('displays light fallback background when image is null', (
      tester,
    ) async {
      await tester.pumpWidget(
        createWidget(createPerson(image: null), themeMode: ThemeMode.light),
      );

      expect(find.byType(Image), findsNothing);

      expect(
        find.byWidgetPredicate(
          (widget) =>
              widget is ColoredBox &&
              widget.color == LightColors.inputSurface,
        ),
        findsOneWidget,
      );
    });

    testWidgets('uses network image when image URL exists', (tester) async {
      await tester.pumpWidget(
        createWidget(createPerson(image: 'https://example.com/actor.jpg')),
      );

      final imageFinder = find.byType(Image);
      expect(imageFinder, findsOneWidget);

      final image = tester.widget<Image>(imageFinder);

      expect(image.image, isA<NetworkImage>());
      expect(image.fit, BoxFit.cover);
      expect(image.alignment, Alignment.topCenter);
      expect(image.errorBuilder, isNotNull);
    });
  });
}
