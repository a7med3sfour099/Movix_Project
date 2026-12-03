import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:movixapp/features/search/widgets/search_skeleton.dart';

void main() {
  Widget wrap(Widget child) {
    return MaterialApp(
      home: Scaffold(body: child),
    );
  }

  group('SearchSkeleton', () {
    testWidgets('renders SearchSkeleton with a ListView', (tester) async {
      await tester.pumpWidget(wrap(const SearchSkeleton()));

      expect(find.byType(SearchSkeleton), findsOneWidget);
      expect(find.byType(ListView), findsOneWidget);
    });

    testWidgets('renders 6 skeleton items with poster and arrow icons', (tester) async {
      await tester.pumpWidget(
        wrap(
          const SizedBox(
            height: 1000,
            child: SearchSkeleton(),
          ),
        ),
      );

      expect(find.byIcon(Symbols.movie), findsNWidgets(6));
      expect(find.byIcon(Symbols.chevron_right), findsNWidgets(6));
    });
  });
}