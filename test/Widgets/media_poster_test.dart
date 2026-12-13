import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:movixapp/Widgets/media_poster.dart';
import 'package:movixapp/l10n/app_localizations.dart';

Widget wrap(Widget child) {
  return MaterialApp(
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(body: child),
  );
}

void main() {
  group('MediaPoster Static Methods', () {
    test('isUnreleased returns true for future dates', () {
      final futureDate = DateTime.now().add(const Duration(days: 30));
      final dateStr =
          '${futureDate.year}-${futureDate.month.toString().padLeft(2, '0')}-${futureDate.day.toString().padLeft(2, '0')}';

      expect(MediaPoster.isUnreleased(dateStr), isTrue);
    });

    test('isUnreleased returns false for past dates and invalid strings', () {
      expect(MediaPoster.isUnreleased('2000-01-01'), isFalse);
      expect(MediaPoster.isUnreleased(null), isFalse);
      expect(MediaPoster.isUnreleased(''), isFalse);
    });

    testWidgets('bannerFor returns localized banner text', (tester) async {
      await tester.pumpWidget(
        wrap(
          Builder(
            builder: (context) {
              return Column(
                children: [
                  Text(MediaPoster.bannerFor(context, '2030-01-01')),
                  Text(MediaPoster.bannerFor(context, null)),
                  Text(MediaPoster.bannerFor(context, '')),
                ],
              );
            },
          ),
        ),
      );

      final context = tester.element(find.byType(Scaffold));
      final l10n = AppLocalizations.of(context)!;

      expect(find.text(l10n.comingSoon), findsOneWidget);
      expect(find.text(l10n.stayTuned), findsNWidgets(2));
    });
  });

  group('MediaPoster Widget', () {
    testWidgets('renders fallback placeholder when url is null', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrap(const MediaPoster(url: null, placeholderIcon: Icons.broken_image)),
      );

      expect(find.byIcon(Icons.broken_image), findsOneWidget);
    });

    testWidgets('renders banner text when bannerText is provided', (
      tester,
    ) async {
      await _pumpAndGetLocalization(
        tester,
        const MediaPoster(url: null, bannerText: 'COMING SOON'),
      );

      expect(find.text('COMING SOON'), findsOneWidget);
    });

    testWidgets('renders compact corner ribbon banner when compact is true', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrap(
          const SizedBox(
            width: 150,
            height: 225,
            child: MediaPoster(
              url: null,
              bannerText: 'COMING SOON',
              compact: true,
            ),
          ),
        ),
      );

      expect(find.text('COMING SOON'), findsOneWidget);
    });
  });
}

Future<AppLocalizations> _pumpAndGetLocalization(
  WidgetTester tester,
  Widget child,
) async {
  await tester.pumpWidget(wrap(child));

  final context = tester.element(find.byType(Scaffold));
  return AppLocalizations.of(context)!;
}
