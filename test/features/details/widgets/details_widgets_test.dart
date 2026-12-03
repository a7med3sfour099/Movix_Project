import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:movixapp/Widgets/expandable_text.dart';
import 'package:movixapp/Widgets/info_chip.dart';
import 'package:movixapp/Widgets/person_avatar.dart';
import 'package:movixapp/Widgets/underline_tabs.dart';
import 'package:movixapp/features/details/data/cast_member.dart';
import 'package:movixapp/features/details/data/media_details.dart';
import 'package:movixapp/features/details/widgets/cast_grid.dart';
import 'package:movixapp/features/details/widgets/media_about_tab.dart';
import 'package:movixapp/features/details/widgets/media_header.dart';
import 'package:movixapp/features/details/widgets/star_rating.dart';
import 'package:movixapp/features/details/widgets/trailer_section.dart';
import 'package:movixapp/features/details/widgets/watch_section.dart';

const _movie = MediaDetails(
  id: 12,
  type: 'movie',
  title: 'Test movie',
  overview: 'A short overview.',
  date: '2021-03-04',
  year: '2021',
  runtime: '2h 5m',
  rating: '7.5',
  rawRating: 7.5,
  voteCount: 100,
  certification: 'PG-13',
  language: 'English',
  genres: ['Drama'],
  poster: null,
  backdrop: null,
  trailerKey: null,
  cast: [],
  status: 'Released',
);

void main() {
  Widget app(Widget child) => MaterialApp(
        home: Scaffold(body: SingleChildScrollView(child: child)),
      );

  testWidgets('MediaHeader renders title, metadata, and genres', (tester) async {
    await tester.pumpWidget(app(const MediaHeader(details: _movie)));

    expect(find.text('Test movie'), findsOneWidget);
    expect(find.text('MOVIE • 2021'), findsOneWidget);
    expect(find.text('English'), findsOneWidget);
    expect(find.text('Drama'), findsOneWidget);
  });

  testWidgets('MediaAboutTab shows overview and average rating',
      (tester) async {
    await tester.pumpWidget(app(const MediaAboutTab(details: _movie)));

    expect(find.text('Overview'), findsOneWidget);
    expect(find.text('A short overview.'), findsOneWidget);
    expect(find.text('Average Rating'), findsOneWidget);
    expect(find.byType(StarRating), findsOneWidget);
  });

  testWidgets('MediaAboutTab provides fallback when overview is empty',
      (tester) async {
    final details = MediaDetails(
      id: _movie.id,
      type: _movie.type,
      title: _movie.title,
      overview: '',
      date: _movie.date,
      year: _movie.year,
      runtime: _movie.runtime,
      rating: _movie.rating,
      rawRating: _movie.rawRating,
      voteCount: _movie.voteCount,
      certification: _movie.certification,
      language: _movie.language,
      genres: _movie.genres,
      poster: _movie.poster,
      backdrop: _movie.backdrop,
      trailerKey: _movie.trailerKey,
      cast: _movie.cast,
      status: _movie.status,
    );
    await tester.pumpWidget(app(MediaAboutTab(details: details)));

    expect(find.text('No overview available yet.'), findsOneWidget);
  });

  testWidgets('StarRating draws five stars', (tester) async {
    await tester.pumpWidget(app(const StarRating(score: 8)));

    expect(find.byIcon(Symbols.star), findsNWidgets(5));
  });

  testWidgets('CastGrid displays an empty-cast message', (tester) async {
    await tester.pumpWidget(app(const CastGrid(cast: [])));

    expect(find.text('Cast not announced yet'), findsOneWidget);
  });

  testWidgets('CastGrid displays up to maxItems cast members',
      (tester) async {
    const cast = [
      CastMember(id: 1, name: 'Actor One', character: 'Role One'),
      CastMember(id: 2, name: 'Actor Two', character: 'Role Two'),
    ];
    await tester.pumpWidget(app(const CastGrid(cast: cast, maxItems: 1)));

    expect(find.byType(PersonAvatar), findsOneWidget);
    expect(find.text('Actor One'), findsOneWidget);
    expect(find.text('Actor Two'), findsNothing);
  });

  testWidgets('TrailerSection displays fallback when no trailer is available',
      (tester) async {
    await tester.pumpWidget(app(const TrailerSection(videoKey: null)));

    expect(find.text('Official Trailer'), findsOneWidget);
    expect(find.text('Trailer not available yet'), findsOneWidget);
  });

  testWidgets('WatchSection uses media type in its title', (tester) async {
    await tester.pumpWidget(app(const WatchSection(details: _movie)));

    expect(find.text('Watch Movie'), findsOneWidget);
    expect(find.text('WATCHING SOON'), findsOneWidget);
  });

  testWidgets('basic shared detail widgets render and respond to tab taps',
      (tester) async {
    var selected = -1;
    await tester.pumpWidget(
      app(
        Column(
          children: [
            const InfoChip(text: 'Drama'),
            const PersonAvatar(name: 'Actor'),
            const UnderlineTabs(
              tabs: ['About', 'Cast'],
              selectedIndex: 0,
              onTap: _noop,
            ),
            const ExpandableText(text: 'Short text'),
            UnderlineTabs(
              tabs: const ['About', 'Cast'],
              selectedIndex: 0,
              onTap: (index) => selected = index,
            ),
          ],
        ),
      ),
    );

    expect(find.text('Drama'), findsOneWidget);
    expect(find.text('Actor'), findsOneWidget);
    await tester.tap(find.text('Cast').last);
    expect(selected, 1);
  });
}

void _noop(int _) {}
