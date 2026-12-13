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
import 'package:movixapp/l10n/app_localizations.dart';

const _movie = MediaDetails(
  id: 12,
  type: 'movie',
  title: 'Test movie',
  overview: 'A short overview.',
  date: '2021-03-04',
  year: '2021',
  runtimeMinutes: 125,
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
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(body: SingleChildScrollView(child: child)),
  );

  testWidgets('MediaHeader renders title, metadata, and genres', (
    tester,
  ) async {
    await tester.pumpWidget(app(const MediaHeader(details: _movie)));

    final context = tester.element(find.byType(MediaHeader));
    final l10n = AppLocalizations.of(context)!;

    expect(find.text('Test movie'), findsOneWidget);
    expect(find.text('${l10n.movie} • 2021'), findsOneWidget);
    expect(find.text('English'), findsOneWidget);
    expect(find.text('Drama'), findsOneWidget);
  });

  testWidgets('MediaAboutTab shows overview and average rating', (
    tester,
  ) async {
    await tester.pumpWidget(app(const MediaAboutTab(details: _movie)));

    final context = tester.element(find.byType(MediaAboutTab));
    final l10n = AppLocalizations.of(context)!;

    expect(find.text(l10n.overview), findsOneWidget);
    expect(find.text('A short overview.'), findsOneWidget);
    expect(find.text(l10n.averageRating), findsOneWidget);
    expect(find.byType(StarRating), findsOneWidget);
  });

  testWidgets('MediaAboutTab provides fallback when overview is empty', (
    tester,
  ) async {
    final details = MediaDetails(
      id: _movie.id,
      type: _movie.type,
      title: _movie.title,
      overview: '',
      date: _movie.date,
      year: _movie.year,
      runtimeMinutes: _movie.runtimeMinutes,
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

    final context = tester.element(find.byType(MediaAboutTab));
    final l10n = AppLocalizations.of(context)!;

    expect(find.text(l10n.noOverviewAvailable), findsOneWidget);
  });

  testWidgets('StarRating draws five stars', (tester) async {
    await tester.pumpWidget(app(const StarRating(score: 8)));

    expect(find.byIcon(Symbols.star), findsNWidgets(5));
  });

  testWidgets('CastGrid displays an empty-cast message', (tester) async {
    await tester.pumpWidget(app(const CastGrid(cast: [])));

    final context = tester.element(find.byType(CastGrid));
    final l10n = AppLocalizations.of(context)!;

    expect(find.text(l10n.castNotAnnouncedYet), findsOneWidget);
  });

  testWidgets('CastGrid displays up to maxItems cast members', (tester) async {
    const cast = [
      CastMember(id: 1, name: 'Actor One', character: 'Role One'),
      CastMember(id: 2, name: 'Actor Two', character: 'Role Two'),
    ];
    await tester.pumpWidget(app(const CastGrid(cast: cast, maxItems: 1)));

    expect(find.byType(PersonAvatar), findsOneWidget);
    expect(find.text('Actor One'), findsOneWidget);
    expect(find.text('Actor Two'), findsNothing);
  });

  testWidgets('TrailerSection displays fallback when no trailer is available', (
    tester,
  ) async {
    await tester.pumpWidget(app(const TrailerSection(videoKey: null)));

    final context = tester.element(find.byType(TrailerSection));
    final l10n = AppLocalizations.of(context)!;

    expect(find.text(l10n.officialTrailer), findsOneWidget);
    expect(find.text(l10n.trailerNotAvailable), findsOneWidget);
  });

  testWidgets('WatchSection uses media type in its title', (tester) async {
    await tester.pumpWidget(app(const WatchSection(details: _movie)));

    final context = tester.element(find.byType(WatchSection));
    final l10n = AppLocalizations.of(context)!;

    expect(find.text(l10n.watchMovie), findsOneWidget);
    expect(find.text(l10n.watchingSoon), findsOneWidget);
  });

  testWidgets('basic shared detail widgets render and respond to tab taps', (
    tester,
  ) async {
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
