import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:movixapp/core/theme/app_theme_cubit.dart';

void main() {
  group('ThemeCubit', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    test('defaults to dark mode', () async {
      final cubit = await ThemeCubit.create();

      expect(cubit.state, ThemeMode.dark);

      await cubit.close();
    });

    test('loads saved light mode', () async {
      SharedPreferences.setMockInitialValues({'isDarkMode': false});

      final cubit = await ThemeCubit.create();

      expect(cubit.state, ThemeMode.light);

      await cubit.close();
    });

    test('loads saved dark mode', () async {
      SharedPreferences.setMockInitialValues({'isDarkMode': true});

      final cubit = await ThemeCubit.create();

      expect(cubit.state, ThemeMode.dark);

      await cubit.close();
    });

    test('switches to light mode and saves it', () async {
      final cubit = await ThemeCubit.create();

      await cubit.toggleTheme(false);

      expect(cubit.state, ThemeMode.light);

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getBool('isDarkMode'), false);

      await cubit.close();
    });

    test('switches to dark mode and saves it', () async {
      SharedPreferences.setMockInitialValues({'isDarkMode': false});

      final cubit = await ThemeCubit.create();

      await cubit.toggleTheme(true);

      expect(cubit.state, ThemeMode.dark);

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getBool('isDarkMode'), true);

      await cubit.close();
    });
  });
}
