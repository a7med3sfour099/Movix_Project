class LanguageSelectionState {
  final String selectedLanguage;
  final bool isSaving;

  const LanguageSelectionState({
    required this.selectedLanguage,
    this.isSaving = false,
  });

  LanguageSelectionState copyWith({String? selectedLanguage, bool? isSaving}) {
    return LanguageSelectionState(
      selectedLanguage: selectedLanguage ?? this.selectedLanguage,
      isSaving: isSaving ?? this.isSaving,
    );
  }
}
