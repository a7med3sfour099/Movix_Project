
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeCubit extends Cubit<ThemeMode> {
  ThemeCubit(super.initialState);

  static const String _themeKey = 'isDarkMode';

  static Future<ThemeCubit> create() async {
    final prefs = await SharedPreferences.getInstance();

    final isDarkMode = prefs.getBool(_themeKey) ?? true;

    return ThemeCubit(
      isDarkMode ? ThemeMode.dark : ThemeMode.light,
    );
  }

  Future<void> toggleTheme(bool isDarkMode) async {
    await setTheme(
      isDarkMode ? ThemeMode.dark : ThemeMode.light,
    );
  }

  Future<void> setTheme(ThemeMode themeMode) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setBool(
      _themeKey,
      themeMode == ThemeMode.dark,
    );

    emit(themeMode);
  }
}
