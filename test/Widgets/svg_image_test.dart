import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_svg/svg.dart';
import 'package:movixapp/Widgets/svg_image.dart';

void main() {
  group('SvgImage', () {
    testWidgets('renders SvgPicture.asset', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SvgImage(
              path: 'assets/icons/star.svg',
              size: 24,
            ),
          ),
        ),
      );

      expect(find.byType(SvgPicture), findsOneWidget);
    });
  });
}
