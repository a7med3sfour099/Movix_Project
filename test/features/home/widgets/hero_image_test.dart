
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:movixapp/core/constants/app_colors.dart';
import 'package:movixapp/features/home/widgets/hero_image.dart';

void main() {
  Widget createWidget({
    String? url,
    ThemeMode themeMode = ThemeMode.dark,
  }) {
    return MaterialApp(
      theme: ThemeData.light(),
      darkTheme: ThemeData.dark(),
      themeMode: themeMode,
      home: Scaffold(
        body: Center(child: HeroImage(url: url)),
      ),
    );
  }

  group('HeroImage', () {
    testWidgets('displays dark fallback background when URL is null', (
      tester,
    ) async {
      await tester.pumpWidget(createWidget());

      expect(find.byType(Image), findsNothing);

      final fallbackFinder = find.byWidgetPredicate(
        (widget) =>
            widget is ColoredBox && widget.color == AppColors.quaternary,
      );

      expect(fallbackFinder, findsOneWidget);
    });

    testWidgets('displays light fallback background when URL is null', (
      tester,
    ) async {
      await tester.pumpWidget(
        createWidget(themeMode: ThemeMode.light),
      );

      expect(find.byType(Image), findsNothing);

      final fallbackFinder = find.byWidgetPredicate(
        (widget) =>
            widget is ColoredBox && widget.color == LightColors.inputSurface,
      );

      expect(fallbackFinder, findsOneWidget);
    });

    testWidgets('displays network image when URL is provided', (tester) async {
      const imageUrl = 'https://example.com/movie.jpg';

      await tester.pumpWidget(createWidget(url: imageUrl));

      final image = tester.widget<Image>(find.byType(Image));

      expect(image.image, isA<NetworkImage>());
      expect((image.image as NetworkImage).url, imageUrl);
      expect(image.fit, BoxFit.cover);
      expect(image.errorBuilder, isNotNull);
    });

    testWidgets('uses dark fallback background when image fails to load', (
      tester,
    ) async {
      await tester.pumpWidget(
        createWidget(url: 'https://example.com/invalid.jpg'),
      );

      final image = tester.widget<Image>(find.byType(Image));

      final fallback = image.errorBuilder!(
        tester.element(find.byType(Image)),
        Exception('Image loading failed'),
        StackTrace.current,
      );

      expect(fallback, isA<ColoredBox>());
      expect(
        (fallback as ColoredBox).color,
        AppColors.quaternary,
      );
    });

    testWidgets('uses light fallback background when image fails to load', (
      tester,
    ) async {
      await tester.pumpWidget(
        createWidget(
          url: 'https://example.com/invalid.jpg',
          themeMode: ThemeMode.light,
        ),
      );

      final image = tester.widget<Image>(find.byType(Image));

      final fallback = image.errorBuilder!(
        tester.element(find.byType(Image)),
        Exception('Image loading failed'),
        StackTrace.current,
      );

      expect(fallback, isA<ColoredBox>());
      expect(
        (fallback as ColoredBox).color,
        LightColors.inputSurface,
      );
    });
  });
}
