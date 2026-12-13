import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:movixapp/core/localization/locale_cubit.dart';

void main() {
  group('LocaleCubit', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    test('defaults to English when no language is saved', () async {
      final cubit = await LocaleCubit.create();

      expect(cubit.state.languageCode, 'en');

      await cubit.close();
    });

    test('loads saved Arabic language', () async {
      SharedPreferences.setMockInitialValues({'language_code': 'ar'});

      final cubit = await LocaleCubit.create();

      expect(cubit.state.languageCode, 'ar');

      await cubit.close();
    });

    test('changes language to Arabic and saves it', () async {
      final cubit = await LocaleCubit.create();

      await cubit.changeLanguage('ar');

      expect(cubit.state.languageCode, 'ar');

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('language_code'), 'ar');

      await cubit.close();
    });

    test('changes language back to English', () async {
      SharedPreferences.setMockInitialValues({'language_code': 'ar'});

      final cubit = await LocaleCubit.create();

      await cubit.changeLanguage('en');

      expect(cubit.state.languageCode, 'en');

      await cubit.close();
    });

    test('ignores unsupported language codes', () async {
      final cubit = await LocaleCubit.create();

      await cubit.changeLanguage('fr');

      expect(cubit.state.languageCode, 'en');

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('language_code'), isNull);

      await cubit.close();
    });

    test('does not save when selecting current language', () async {
      final cubit = await LocaleCubit.create();

      await cubit.changeLanguage('en');

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('language_code'), isNull);

      await cubit.close();
    });
  });
}
