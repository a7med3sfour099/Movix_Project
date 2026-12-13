import 'package:flutter_test/flutter_test.dart';
import 'package:movixapp/features/settings/cubit/language_selection_cubit.dart';

void main() {
  group('LanguageSelectionCubit', () {
    late LanguageSelectionCubit cubit;

    setUp(() {
      cubit = LanguageSelectionCubit('en');
    });

    tearDown(() async {
      await cubit.close();
    });

    test('Should initialize with the current language', () {
      expect(cubit.state.selectedLanguage, 'en');
      expect(cubit.state.isSaving, false);
    });

    test('Should select Arabic successfully', () {
      cubit.selectLanguage('ar');

      expect(cubit.state.selectedLanguage, 'ar');
    });

    test('Should select English successfully', () {
      cubit.selectLanguage('ar');
      cubit.selectLanguage('en');

      expect(cubit.state.selectedLanguage, 'en');
    });

    test('Should ignore unsupported language codes', () {
      cubit.selectLanguage('fr');

      expect(cubit.state.selectedLanguage, 'en');
    });

    test('Should ignore selecting the current language', () {
      final previousState = cubit.state;

      cubit.selectLanguage('en');

      expect(cubit.state, same(previousState));
    });

    test('Should update saving state', () {
      cubit.setSaving(true);

      expect(cubit.state.isSaving, true);

      cubit.setSaving(false);

      expect(cubit.state.isSaving, false);
    });

    test('Should prevent language selection while saving', () {
      cubit.setSaving(true);

      cubit.selectLanguage('ar');

      expect(cubit.state.selectedLanguage, 'en');
      expect(cubit.state.isSaving, true);
    });

    test('Should allow language selection after saving finishes', () {
      cubit.setSaving(true);
      cubit.setSaving(false);

      cubit.selectLanguage('ar');

      expect(cubit.state.selectedLanguage, 'ar');
      expect(cubit.state.isSaving, false);
    });

    test('Should ignore invalid language while saving', () {
      cubit.setSaving(true);

      cubit.selectLanguage('fr');

      expect(cubit.state.selectedLanguage, 'en');
      expect(cubit.state.isSaving, true);
    });
  });
}
