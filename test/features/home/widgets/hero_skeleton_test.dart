import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:movixapp/features/home/widgets/hero_skeleton.dart';

void main() {
  Widget createWidget() {
    return const MaterialApp(
      home: Scaffold(body: SingleChildScrollView(child: HeroSkeleton())),
    );
  }

  group('HeroSkeleton', () {
    testWidgets('builds the hero skeleton widget', (tester) async {
      await tester.pumpWidget(createWidget());

      expect(find.byType(HeroSkeleton), findsOneWidget);
      expect(find.byType(ClipRRect), findsOneWidget);
      expect(find.byType(AspectRatio), findsOneWidget);
    });

    testWidgets('displays movie image placeholder with correct aspect ratio', (
      tester,
    ) async {
      await tester.pumpWidget(createWidget());

      final aspectRatio = tester.widget<AspectRatio>(find.byType(AspectRatio));

      expect(aspectRatio.aspectRatio, 0.95);
    });

    testWidgets('displays placeholder containers', (tester) async {
      await tester.pumpWidget(createWidget());

      expect(find.byType(Container), findsWidgets);
    });

    testWidgets('displays shimmer placeholder layout', (tester) async {
      await tester.pumpWidget(createWidget());

      expect(find.byType(Container), findsWidgets);
      expect(find.byType(Row), findsOneWidget);
      expect(find.byType(Column), findsWidgets);
    });
  });
}
