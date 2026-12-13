import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:movixapp/features/home/widgets/home_header.dart';
import 'package:movixapp/l10n/app_localizations.dart';

Widget createLocalizedApp(Widget child) {
  return MaterialApp(
    locale: const Locale('en'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(body: child),
  );
}

void main() {
  group('HomeHeader', () {
    testWidgets('displays Movix branding', (tester) async {
      await tester.pumpWidget(
        createLocalizedApp(
          const HomeHeader(
            imagePath: '',
            onSettingsTap: _noop,
            onProfileTap: _noop,
          ),
        ),
      );

      expect(find.text('MOVIX'), findsOneWidget);
      expect(find.byType(Image), findsOneWidget);
    });

    testWidgets('shows default profile icon when imagePath is empty', (
      tester,
    ) async {
      await tester.pumpWidget(
        createLocalizedApp(
          const HomeHeader(
            imagePath: '',
            onSettingsTap: _noop,
            onProfileTap: _noop,
          ),
        ),
      );

      expect(find.byIcon(Icons.person), findsOneWidget);
    });

    testWidgets('calls settings callback when settings is tapped', (
      tester,
    ) async {
      var tapped = false;

      await tester.pumpWidget(
        createLocalizedApp(
          HomeHeader(
            imagePath: '',
            onSettingsTap: () => tapped = true,
            onProfileTap: _noop,
          ),
        ),
      );

      await tester.tap(find.byIcon(Symbols.settings));
      await tester.pump();

      expect(tapped, isTrue);
    });

    testWidgets('calls profile callback when profile is tapped', (
      tester,
    ) async {
      var tapped = false;

      await tester.pumpWidget(
        createLocalizedApp(
          HomeHeader(
            imagePath: '',
            onSettingsTap: _noop,
            onProfileTap: () => tapped = true,
          ),
        ),
      );

      await tester.tap(find.byIcon(Icons.person));
      await tester.pump();

      expect(tapped, isTrue);
    });

    testWidgets('calls calendar callback when calendar is tapped', (
      tester,
    ) async {
      var tapped = false;

      await tester.pumpWidget(
        createLocalizedApp(
          HomeHeader(
            imagePath: '',
            onSettingsTap: _noop,
            onProfileTap: _noop,
            onCalendarTap: () => tapped = true,
          ),
        ),
      );

      await tester.tap(find.byIcon(Symbols.calendar_month));
      await tester.pump();

      expect(tapped, isTrue);
    });

    testWidgets('disables calendar button when callback is null', (
      tester,
    ) async {
      await tester.pumpWidget(
        createLocalizedApp(
          const HomeHeader(
            imagePath: '',
            onSettingsTap: _noop,
            onProfileTap: _noop,
          ),
        ),
      );

      final calendarButton = tester.widget<IconButton>(
        find.ancestor(
          of: find.byIcon(Symbols.calendar_month),
          matching: find.byType(IconButton),
        ),
      );

      expect(calendarButton.onPressed, isNull);
    });
  });
}

void _noop() {}
