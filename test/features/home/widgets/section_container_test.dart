import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:movixapp/core/localization/locale_cubit.dart';
import 'package:movixapp/core/network/app_exceptions.dart';
import 'package:movixapp/core/network/result.dart';
import 'package:movixapp/features/home/data/media_item.dart';
import 'package:movixapp/features/home/widgets/media_card.dart';
import 'package:movixapp/features/home/widgets/section_container.dart';
import 'package:movixapp/features/home/widgets/section_skeleton.dart';
import 'package:movixapp/l10n/app_localizations.dart';

class MockLocaleCubit extends Mock implements LocaleCubit {
  final StreamController<Locale> _controller =
      StreamController<Locale>.broadcast();

  @override
  Locale get state => const Locale('en');

  @override
  Stream<Locale> get stream => _controller.stream;

  @override
  Future<void> changeLanguage(String languageCode) async {}

  @override
  bool get isClosed => false;

  @override
  Future<void> close() async {
    await _controller.close();
  }
}

MediaItem createItem({
  int id = 1,
  String title = 'Test Movie',
  String type = 'movie',
}) {
  return MediaItem(
    id: id,
    title: title,
    year: '2020',
    date: '2020-01-01',
    type: type,
    rating: '8.0',
  );
}

Widget createTestWidget({required Widget child}) {
  return BlocProvider<LocaleCubit>.value(
    value: MockLocaleCubit(),
    child: MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: child),
    ),
  );
}

void main() {
  group('SectionContainer', () {
    testWidgets('shows skeleton while loading', (tester) async {
      final completer = Completer<Result<List<MediaItem>>>();

      await tester.pumpWidget(
        createTestWidget(
          child: SectionContainer(
            title: 'Popular Movies',
            fetch: () => completer.future,
          ),
        ),
      );

      expect(find.byType(SectionSkeleton), findsOneWidget);

      completer.complete(const Success([]));
      await tester.pumpAndSettle();
    });

    testWidgets('shows empty message when there are no items', (tester) async {
      await tester.pumpWidget(
        createTestWidget(
          child: SectionContainer(
            title: 'Popular Movies',
            fetch: () async => const Success([]),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('Nothing here yet'), findsOneWidget);
    });

    testWidgets('displays media items when loaded', (tester) async {
      final items = [
        createItem(id: 1, title: 'Movie One'),
        createItem(id: 2, title: 'Movie Two'),
      ];

      await tester.pumpWidget(
        createTestWidget(
          child: SectionContainer(
            title: 'Popular Movies',
            fetch: () async => Success(items),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.byType(MediaCard), findsNWidgets(2));
      expect(find.text('Movie One'), findsOneWidget);
      expect(find.text('Movie Two'), findsOneWidget);
    });

    testWidgets('shows error message and retry button on failure', (
      tester,
    ) async {
      await tester.pumpWidget(
        createTestWidget(
          child: SectionContainer(
            title: 'Popular Movies',
            fetch: () async => const Failure(NetworkException()),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(
        find.text('No internet connection. Please check your network.'),
        findsOneWidget,
      );
      expect(find.text('Try again'), findsOneWidget);
    });

    testWidgets('retries fetching items when Try again is tapped', (
      tester,
    ) async {
      var attempts = 0;

      await tester.pumpWidget(
        createTestWidget(
          child: SectionContainer(
            title: 'Popular Movies',
            fetch: () async {
              attempts++;

              if (attempts == 1) {
                return const Failure(NetworkException());
              }

              return Success([createItem(title: 'Recovered Movie')]);
            },
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(attempts, 1);
      expect(find.text('Try again'), findsOneWidget);

      await tester.tap(find.text('Try again'));
      await tester.pumpAndSettle();

      expect(attempts, 2);
      expect(find.text('Recovered Movie'), findsOneWidget);
      expect(find.text('Try again'), findsNothing);
    });

    testWidgets('calls onSeeMore when See More is tapped', (tester) async {
      var tapped = false;

      await tester.pumpWidget(
        createTestWidget(
          child: SectionContainer(
            title: 'Popular Movies',
            fetch: () async => const Success([]),
            onSeeMore: () => tapped = true,
          ),
        ),
      );

      await tester.pumpAndSettle();

      await tester.tap(find.text('See More'));
      await tester.pump();

      expect(tapped, isTrue);
    });
  });
}
