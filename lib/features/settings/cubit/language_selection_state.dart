class LanguageSelectionState {
  final String selectedLanguage;

  const LanguageSelectionState({required this.selectedLanguage});

  LanguageSelectionState copyWith({String? selectedLanguage}) {
    return LanguageSelectionState(
      selectedLanguage: selectedLanguage ?? this.selectedLanguage,
    );
  }
}
