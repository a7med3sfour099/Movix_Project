import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocaleCubit extends Cubit<Locale> {
  static const String _languageKey = 'language_code';

  final SharedPreferences _preferences;

  LocaleCubit._(super.initialLocale, this._preferences);

  static Future<LocaleCubit> create() async {
    final preferences = await SharedPreferences.getInstance();

    final savedLanguage = preferences.getString(_languageKey) ?? 'en';

    return LocaleCubit._(Locale(savedLanguage), preferences);
  }

  Future<void> changeLanguage(String languageCode) async {
    if (!['en', 'ar'].contains(languageCode)) return;

    if (state.languageCode == languageCode) return;

    final saved = await _preferences.setString(_languageKey, languageCode);

    if (!saved) {
      throw StateError('Failed to save language preference.');
    }

    emit(Locale(languageCode));
  }
}
