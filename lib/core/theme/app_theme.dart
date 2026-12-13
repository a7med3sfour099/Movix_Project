
import 'package:flutter/material.dart';
import 'package:movixapp/core/constants/app_colors.dart';

class AppTheme {
  AppTheme._();

  static final ThemeData darkTheme = ThemeData(
    brightness: Brightness.dark,
    scaffoldBackgroundColor: AppColors.background,
    canvasColor: AppColors.background,
    colorScheme: const ColorScheme.dark(
      primary: AppColors.primary,
      secondary: AppColors.secondary,
      surface: AppColors.background,
      onPrimary: AppColors.background,
      onSecondary: AppColors.background,
      onSurface: AppColors.secondary,
      error: AppColors.error,
      onError: AppColors.secondary,
    ),
    dividerColor: AppColors.border,
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {
        TargetPlatform.android: NoTransitionBuilder(),
        TargetPlatform.iOS: NoTransitionBuilder(),
      },
    ),
  );

  static final ThemeData lightTheme = ThemeData(
    brightness: Brightness.light,
    scaffoldBackgroundColor: LightColors.background,
    canvasColor: LightColors.background,
    colorScheme: const ColorScheme.light(
      primary: LightColors.primary,
      secondary: LightColors.secondaryBrand,
      surface: LightColors.background,
      onPrimary: Colors.white,
      onSecondary: Colors.white,
      onSurface: LightColors.secondary,
      error: LightColors.error,
      onError: Colors.white,
    ),
    dividerColor: LightColors.border,
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {
        TargetPlatform.android: NoTransitionBuilder(),
        TargetPlatform.iOS: NoTransitionBuilder(),
      },
    ),
  );
}

class NoTransitionBuilder extends PageTransitionsBuilder {
  const NoTransitionBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    return child;
  }
}
