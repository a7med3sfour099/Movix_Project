import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:movixapp/core/bottom_bar_cubit.dart';
import 'package:movixapp/core/network/internet_cubit.dart';
import 'package:movixapp/features/actors/screens/photos_screen.dart';
import 'package:movixapp/l10n/app_localizations.dart';

class MockInternetCubit extends Mock implements InternetCubit {}

void main() {
  late MockInternetCubit internetCubit;
  late BottomBarCubit bottomBarCubit;

  const photos = [
    'https://image.tmdb.org/t/p/w500/photo1.jpg',
    'https://image.tmdb.org/t/p/w500/photo2.jpg',
    'https://image.tmdb.org/t/p/w500/photo3.jpg',
  ];

  setUp(() {
    internetCubit = MockInternetCubit();
    bottomBarCubit = BottomBarCubit();

    when(() => internetCubit.state).thenReturn(const InternetState());
    when(
      () => internetCubit.stream,
    ).thenAnswer((_) => const Stream<InternetState>.empty());
  });

  tearDown(() async {
    await bottomBarCubit.close();
  });

  Widget createWidget({
    List<String> testPhotos = photos,
    String title = 'Test Actor',
  }) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<InternetCubit>.value(value: internetCubit),
        BlocProvider<BottomBarCubit>.value(value: bottomBarCubit),
      ],
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: PhotosScreen(title: title, photos: testPhotos),
      ),
    );
  }

  Finder photoFinder(String url) {
    return find.byWidgetPredicate(
      (widget) =>
          widget is Image &&
          widget.image is NetworkImage &&
          (widget.image as NetworkImage).url == url,
    );
  }

  group('PhotosScreen', () {
    testWidgets('renders the screen title', (tester) async {
      await tester.pumpWidget(createWidget());

      expect(find.text('Test Actor'), findsOneWidget);
    });

    testWidgets('renders photos in the grid', (tester) async {
      await tester.pumpWidget(createWidget());

      // GridView.builder creates only the visible items initially.
      expect(find.byType(GridView), findsOneWidget);
      expect(find.byType(Image), findsAtLeastNWidgets(1));

      await tester.scrollUntilVisible(
        photoFinder(photos.last),
        300,
        scrollable: find.byType(Scrollable).first,
      );

      expect(photoFinder(photos.last), findsOneWidget);
    });

    testWidgets('renders an empty grid when there are no photos', (
      tester,
    ) async {
      await tester.pumpWidget(createWidget(testPhotos: const []));

      expect(find.byType(GridView), findsOneWidget);
      expect(find.byType(Image), findsNothing);
    });

    testWidgets('opens the fullscreen photo viewer when a photo is tapped', (
      tester,
    ) async {
      await tester.pumpWidget(createWidget());

      await tester.tap(find.byType(Image).first);
      await tester.pumpAndSettle();

      expect(find.byType(InteractiveViewer), findsOneWidget);
      expect(find.byIcon(Icons.close), findsOneWidget);
    });

    testWidgets('closes the fullscreen photo viewer', (tester) async {
      await tester.pumpWidget(createWidget());

      await tester.tap(find.byType(Image).first);
      await tester.pumpAndSettle();

      expect(find.byType(InteractiveViewer), findsOneWidget);

      await tester.tap(find.byIcon(Icons.close));
      await tester.pumpAndSettle();

      expect(find.byType(InteractiveViewer), findsNothing);
    });
  });
}
