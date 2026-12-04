import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:movixapp/Widgets/media_poster.dart';

void main() {
  group('MediaPoster Static Methods', () {
    test('isUnreleased returns true for future dates', () {
      final futureDate = DateTime.now().add(const Duration(days: 30));
      final dateStr = '${futureDate.year}-${futureDate.month.toString().padLeft(2, '0')}-${futureDate.day.toString().padLeft(2, '0')}';
      expect(MediaPoster.isUnreleased(dateStr), isTrue);
    });

    test('isUnreleased returns false for past dates and invalid strings', () {
      expect(MediaPoster.isUnreleased('2000-01-01'), isFalse);
      expect(MediaPoster.isUnreleased(null), isFalse);
      expect(MediaPoster.isUnreleased(''), isFalse);
    });

    test('bannerFor returns COMING SOON or STAY TUNED correctly', () {
      expect(MediaPoster.bannerFor('2025-12-01'), MediaPoster.comingSoon);
      expect(MediaPoster.bannerFor(null), MediaPoster.stayTuned);
      expect(MediaPoster.bannerFor(''), MediaPoster.stayTuned);
    });
  });

  group('MediaPoster Widget', () {
    testWidgets('renders fallback placeholder when url is null', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: MediaPoster(
              url: null,
              placeholderIcon: Icons.broken_image,
            ),
          ),
        ),
      );

      expect(find.byIcon(Icons.broken_image), findsOneWidget);
    });

    testWidgets('renders banner text when bannerText is provided', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: MediaPoster(
              url: null,
              bannerText: MediaPoster.comingSoon,
            ),
          ),
        ),
      );

      expect(find.text(MediaPoster.comingSoon), findsOneWidget);
    });

    testWidgets('renders compact corner ribbon banner when compact is true', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 150,
              height: 225,
              child: MediaPoster(
                url: null,
                bannerText: MediaPoster.comingSoon,
                compact: true,
              ),
            ),
          ),
        ),
      );

      expect(find.text(MediaPoster.comingSoon), findsOneWidget);
    });
  });
}
