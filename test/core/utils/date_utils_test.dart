import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:movixapp/core/utils/date_utils.dart';

void main() {
  group('formatDate', () {
    testWidgets('should format valid date correctly', (tester) async {
      late BuildContext context;

      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (ctx) {
              context = ctx;
              return const SizedBox();
            },
          ),
        ),
      );

      final localizations = MaterialLocalizations.of(context);
      expect(
        formatDate(context, '1995-12-27'),
        localizations.formatMediumDate(DateTime(1995, 12, 27)),
      );
      expect(formatDate(context, null), '');
      expect(formatDate(context, 'invalid-date'), '');
      expect(
        formatDate(context, '2000-01-05'),
        localizations.formatMediumDate(DateTime(2000, 1, 5)),
      );
    });
  });

  group('ageFrom', () {
    test('should return null for null birthday', () {
      expect(ageFrom(null), isNull);
    });

    test('should return null for invalid birthday', () {
      expect(ageFrom('invalid-date'), isNull);
    });

    test('should calculate age using deathday when provided', () {
      expect(ageFrom('1990-05-10', deathday: '2020-05-10'), 30);
    });

    test('should subtract one when birthday has not occurred yet', () {
      expect(ageFrom('1990-12-20', deathday: '2020-12-10'), 29);
    });

    test('should calculate age when birthday has passed', () {
      expect(ageFrom('1990-05-10', deathday: '2020-06-10'), 30);
    });

    test('should calculate age using current date when deathday is omitted', () {
      final today = DateTime.now();
      final birthday = DateTime(today.year - 20, today.month, today.day);

      expect(
        ageFrom(
          '${birthday.year}-${birthday.month.toString().padLeft(2, '0')}-${birthday.day.toString().padLeft(2, '0')}',
        ),
        20,
      );
    });
  });

  group('compactCount', () {
    test('should return number as string below 1000', () {
      expect(compactCount(500), '500');
      expect(compactCount(0), '0');
    });

    test('should format thousands using k', () {
      expect(compactCount(1000), '1k');
      expect(compactCount(420000), '420k');
    });

    test('should round thousands', () {
      expect(compactCount(1500), '2k');
    });

    test('should format millions using M', () {
      expect(compactCount(1200000), '1.2M');
      expect(compactCount(2500000), '2.5M');
    });
  });
}
