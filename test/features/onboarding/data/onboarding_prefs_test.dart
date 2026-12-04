import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:movixapp/features/onboarding/data/onboarding_prefs.dart';

void main() {
  group('OnboardingPrefs', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    test('isSeen returns false by default', () async {
      final seen = await OnboardingPrefs.isSeen();
      expect(seen, isFalse);
    });

    test('markSeen sets isSeen to true', () async {
      await OnboardingPrefs.markSeen();
      final seen = await OnboardingPrefs.isSeen();
      expect(seen, isTrue);
    });

    test('reset clears the seen status', () async {
      await OnboardingPrefs.markSeen();
      expect(await OnboardingPrefs.isSeen(), isTrue);

      await OnboardingPrefs.reset();
      expect(await OnboardingPrefs.isSeen(), isFalse);
    });
  });
}
