import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:movixapp/features/home/cubit/media_grid_state.dart';
import 'package:movixapp/features/home/screens/media_list_screen.dart';
import 'package:movixapp/l10n/app_localizations.dart';

void main() {
  late AppLocalizations l10n;
  final screen = const MediaListScreen(
    title: 'Popular Movies',
    path: '/movie/popular',
  );

  setUp(() {
    l10n = lookupAppLocalizations(const Locale('en'));
  });

  group('MediaListScreen.sortLabel', () {
    test('returns default sort label', () {
      expect(screen.sortLabel(l10n, GridSort.original), l10n.defaultSort);
    });

    test('returns top rated label', () {
      expect(screen.sortLabel(l10n, GridSort.topRated), l10n.topRated);
    });

    test('returns newest label', () {
      expect(screen.sortLabel(l10n, GridSort.newest), l10n.newest);
    });

    test('returns alphabetical label', () {
      expect(screen.sortLabel(l10n, GridSort.title), l10n.sortAZ);
    });
  });
}
