import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:movixapp/features/library/cubit/library_cubit.dart';
import 'package:movixapp/features/library/cubit/library_view_cubit.dart';
import 'package:movixapp/features/library/data/library_filter.dart';

void main() {
  late StreamController<User?> authChanges;
  late LibraryCubit library;
  late LibraryViewCubit viewCubit;

  setUp(() {
    authChanges = StreamController<User?>();

    library = LibraryCubit(authStateChanges: authChanges.stream);
  });

  tearDown(() async {
    await viewCubit.close();
    await library.close();
    await authChanges.close();
  });

  group('LibraryViewCubit - additional coverage', () {
    test('uses saved library tab when initialTab is not provided', () async {
      library.selectTab(LibraryTab.history.index);

      viewCubit = LibraryViewCubit(library: library);

      expect(viewCubit.state.selectedTab, LibraryTab.history);
      expect(viewCubit.pageController.initialPage, LibraryTab.history.index);
    });

    test('clamps invalid saved tab index to the valid range', () async {
      library.selectTab(99);

      viewCubit = LibraryViewCubit(library: library);

      expect(viewCubit.state.selectedTab, LibraryTab.history);
    });

    testWidgets('goToTab animates to the requested page', (tester) async {
      viewCubit = LibraryViewCubit(library: library);

      await tester.pumpWidget(
        MaterialApp(
          home: PageView(
            controller: viewCubit.pageController,
            children: const [
              Text('Favorites page'),
              Text('Watchlist page'),
              Text('History page'),
            ],
          ),
        ),
      );

      // Start animation without blocking the test pump.
      final animation = viewCubit.goToTab(LibraryTab.history);

      await tester.pumpAndSettle();
      await animation;

      expect(viewCubit.state.selectedTab, LibraryTab.history);
      expect(library.state.selectedTab, LibraryTab.history.index);
      expect(find.text('History page'), findsOneWidget);
    });

    testWidgets('pageChanged is ignored while page animation is running', (
      tester,
    ) async {
      viewCubit = LibraryViewCubit(library: library);

      await tester.pumpWidget(
        MaterialApp(
          home: PageView(
            controller: viewCubit.pageController,
            children: const [
              Text('Favorites page'),
              Text('Watchlist page'),
              Text('History page'),
            ],
          ),
        ),
      );

      final animation = viewCubit.goToTab(LibraryTab.watchlist);

      viewCubit.pageChanged(LibraryTab.history.index);

      expect(viewCubit.state.selectedTab, LibraryTab.watchlist);

      await tester.pumpAndSettle();
      await animation;
    });

    test('setFilter does not change other tabs filters', () async {
      viewCubit = LibraryViewCubit(library: library);

      viewCubit.setFilter(LibraryTab.watchlist, MediaFilter.tv);

      expect(viewCubit.state.filters[LibraryTab.watchlist], MediaFilter.tv);
      expect(viewCubit.state.filters[LibraryTab.favorites], MediaFilter.all);
      expect(viewCubit.state.filters[LibraryTab.history], MediaFilter.all);
    });
  });
}
