
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:movixapp/features/settings/cubit/language_selection_state.dart';

class LanguageSelectionCubit extends Cubit<LanguageSelectionState> {
  LanguageSelectionCubit(String currentLanguage)
      : super(
          LanguageSelectionState(
            selectedLanguage: currentLanguage,
          ),
        );

  void selectLanguage(String languageCode) {
    if (!['en', 'ar'].contains(languageCode)) return;

    if (state.selectedLanguage == languageCode) return;

    emit(
      state.copyWith(selectedLanguage: languageCode),
    );
  }
}
