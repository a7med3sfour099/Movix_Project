import 'package:flutter_test/flutter_test.dart';
import 'package:movixapp/core/utils/count_format.dart';

void main() {
  group('CountFormat.vault', () {
    test('should return 0 for zero', () {
      expect(CountFormat.vault(0), '0');
    });

    test('should return 0 for negative numbers', () {
      expect(CountFormat.vault(-100), '0');
    });

    test('should return the number without plus for values below 100', () {
      expect(CountFormat.vault(1), '1');
      expect(CountFormat.vault(50), '50');
      expect(CountFormat.vault(99), '99');
    });

    test('should round down to the nearest 100', () {
      expect(CountFormat.vault(100), '100+');
      expect(CountFormat.vault(150), '100+');
      expect(CountFormat.vault(199), '100+');
      expect(CountFormat.vault(250), '200+');
    });

    test('should format thousands with commas', () {
      expect(CountFormat.vault(1000), '1,000+');
      expect(CountFormat.vault(2450), '2,400+');
      expect(CountFormat.vault(9999), '9,900+');
    });

    test('should cap values at 10000', () {
      expect(CountFormat.vault(10000), '10,000+');
      expect(CountFormat.vault(15000), '10,000+');
      expect(CountFormat.vault(1000000), '10,000+');
    });
  });
}
