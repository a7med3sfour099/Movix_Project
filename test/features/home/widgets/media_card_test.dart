import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:movixapp/features/home/data/media_item.dart';
import 'package:movixapp/features/home/widgets/media_card.dart';
import 'package:movixapp/l10n/app_localizations.dart';

MediaItem createItem({
  int id = 1,
  String title = 'Inception',
  String type = 'movie',
  String year = '2010',
  String date = '2010-07-16',
  String rating = '4.4',
}) {
  return MediaItem(
    id: id,
    title: title,
    year: year,
    date: date,
    type: type,
    rating: rating,
  );
}

Widget createLocalizedApp(Widget child) {
  return MaterialApp(
    locale: const Locale('en'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(body: child),
  );
}

void main() {
  group('MediaCard', () {
    testWidgets('displays movie information', (tester) async {
      await tester.pumpWidget(
        createLocalizedApp(MediaCard(item: createItem())),
      );

      expect(find.text('Inception'), findsOneWidget);
      expect(find.text('MOVIE • 2010'), findsOneWidget);
      expect(find.text('4.4'), findsOneWidget);
    });

    testWidgets('displays TV label for TV items', (tester) async {
      await tester.pumpWidget(
        createLocalizedApp(
          MediaCard(
            item: createItem(type: 'tv', title: 'Breaking Bad'),
          ),
        ),
      );

      expect(find.text('TV • 2010'), findsOneWidget);
      expect(find.text('Breaking Bad'), findsOneWidget);
    });

    testWidgets('omits year when year is empty', (tester) async {
      await tester.pumpWidget(
        createLocalizedApp(MediaCard(item: createItem(year: ''))),
      );

      expect(find.text('MOVIE'), findsOneWidget);
      expect(find.text('MOVIE • '), findsNothing);
    });

    testWidgets('uses custom width', (tester) async {
      await tester.pumpWidget(
        createLocalizedApp(MediaCard(item: createItem(), width: 200)),
      );

      final sizedBox = tester.widget<SizedBox>(
        find
            .descendant(
              of: find.byType(MediaCard),
              matching: find.byWidgetPredicate(
                (widget) => widget is SizedBox && widget.width == 200,
              ),
            )
            .first,
      );

      expect(sizedBox.width, 200);
    });

    testWidgets('calls custom onTap callback', (tester) async {
      var tapped = false;

      await tester.pumpWidget(
        createLocalizedApp(
          MediaCard(item: createItem(), onTap: () => tapped = true),
        ),
      );

      await tester.tap(find.byType(MediaCard));
      await tester.pump();

      expect(tapped, isTrue);
    });

    testWidgets('shows stay tuned banner for upcoming item without date', (
      tester,
    ) async {
      await tester.pumpWidget(
        createLocalizedApp(
          MediaCard(item: createItem(date: ''), upcoming: true),
        ),
      );

      expect(find.text('STAY TUNED'), findsOneWidget);
    });
  });
}
