import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:movixapp/core/network/internet_cubit.dart';
import 'package:movixapp/core/bottom_bar_cubit.dart';
import 'package:movixapp/features/actors/widgets/photo_gallery.dart';
import 'package:movixapp/features/actors/screens/photos_screen.dart';
import 'package:movixapp/l10n/app_localizations.dart';

void main() {
  const photos = [
    'https://image.tmdb.org/t/p/w500/photo1.jpg',
    'https://image.tmdb.org/t/p/w500/photo2.jpg',
    'https://image.tmdb.org/t/p/w500/photo3.jpg',
    'https://image.tmdb.org/t/p/w500/photo4.jpg',
  ];

  Widget createWidget({
    List<String> testPhotos = photos,
    int previewCount = 10,
  }) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<InternetCubit>(create: (_) => InternetCubit()),
        BlocProvider<BottomBarCubit>(create: (_) => BottomBarCubit()),
      ],
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: SingleChildScrollView(
            child: PhotoGallery(
              title: 'Test Actor',
              photos: testPhotos,
              previewCount: previewCount,
            ),
          ),
        ),
      ),
    );
  }

  group('PhotoGallery', () {
    testWidgets('renders gallery title', (tester) async {
      await tester.pumpWidget(createWidget());

      expect(find.text('Photos Gallery'), findsOneWidget);
    });

    testWidgets('displays total photo count', (tester) async {
      await tester.pumpWidget(createWidget());

      expect(find.textContaining('View all 4 photos'), findsOneWidget);
    });

    testWidgets('displays only preview photos', (tester) async {
      await tester.pumpWidget(createWidget(previewCount: 2));

      expect(find.byType(Image), findsNWidgets(2));
    });

    testWidgets('displays all photos when preview count is larger', (
      tester,
    ) async {
      await tester.pumpWidget(createWidget());

      expect(find.byType(Image), findsNWidgets(4));
    });

    testWidgets('does not render when photos list is empty', (tester) async {
      await tester.pumpWidget(createWidget(testPhotos: const []));

      expect(find.byType(PhotoGallery), findsOneWidget);
      expect(find.text('Photos Gallery'), findsNothing);
    });

    testWidgets('opens photo viewer when a photo is tapped', (tester) async {
      await tester.pumpWidget(createWidget());

      await tester.tap(find.byType(Image).first);
      await tester.pumpAndSettle();

      expect(find.byType(InteractiveViewer), findsOneWidget);
      expect(find.byIcon(Icons.close), findsOneWidget);
    });

    testWidgets('opens all photos screen', (tester) async {
      await tester.pumpWidget(createWidget());

      await tester.tap(find.textContaining('View all 4 photos'));
      await tester.pumpAndSettle();

      expect(find.byType(PhotosScreen), findsOneWidget);
      expect(find.text('Test Actor'), findsOneWidget);
    });
  });
}
