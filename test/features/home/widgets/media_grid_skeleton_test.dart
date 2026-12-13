import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:movixapp/features/home/widgets/media_grid_skeleton.dart';

void main() {
  Widget createWidget() {
    return const MaterialApp(home: Scaffold(body: MediaGridSkeleton()));
  }

  group('MediaGridSkeleton', () {
    testWidgets('builds the skeleton widget', (tester) async {
      await tester.pumpWidget(createWidget());

      expect(find.byType(MediaGridSkeleton), findsOneWidget);
      expect(find.byType(GridView), findsOneWidget);
    });

    testWidgets('displays four skeleton items', (tester) async {
      await tester.pumpWidget(createWidget());

      final grid = tester.widget<GridView>(find.byType(GridView));

      expect(grid.childrenDelegate.estimatedChildCount, 4);
    });

    testWidgets('uses a two-column grid', (tester) async {
      await tester.pumpWidget(createWidget());

      final grid = tester.widget<GridView>(find.byType(GridView));
      final delegate =
          grid.gridDelegate as SliverGridDelegateWithFixedCrossAxisCount;

      expect(delegate.crossAxisCount, 2);
      expect(delegate.crossAxisSpacing, 12);
      expect(delegate.mainAxisSpacing, 16);
      expect(delegate.mainAxisExtent, 280);
    });

    testWidgets('uses the expected grid padding', (tester) async {
      await tester.pumpWidget(createWidget());

      final grid = tester.widget<GridView>(find.byType(GridView));

      expect(grid.padding, const EdgeInsetsDirectional.fromSTEB(16, 8, 16, 24));
    });
  });
}
