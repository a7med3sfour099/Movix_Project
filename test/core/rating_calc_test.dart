import 'package:flutter_test/flutter_test.dart';
import 'package:movixapp/core/rating_calc.dart';

void main() {
  group('toFiveScale', () {
    test('should convert TMDB rating to five scale', () {
      expect(toFiveScale(8.0), 4.0);
      expect(toFiveScale(10.0), 5.0);
      expect(toFiveScale(6.0), 3.0);
    });

    test('should return zero for zero rating', () {
      expect(toFiveScale(0), 0);
    });

    test('should handle decimal ratings', () {
      expect(toFiveScale(7.5), 3.75);
    });
  });

  group('formatRating', () {
    test('should return NR for zero rating', () {
      expect(formatRating(0), 'NR');
    });

    test('should format rating to one decimal place', () {
      expect(formatRating(8.0), '4.0');
      expect(formatRating(7.5), '3.8');
      expect(formatRating(9.2), '4.6');
    });

    test('should handle maximum rating', () {
      expect(formatRating(10), '5.0');
    });

    test('should handle decimal rounding', () {
      expect(formatRating(6.7), '3.4');
    });
  });
}
