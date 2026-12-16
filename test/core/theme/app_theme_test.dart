import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:movixapp/core/theme/app_theme.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('AppTheme', () {
    group('Dark Theme', () {
      final theme = AppTheme.darkTheme;

      test('should use dark brightness', () {
        expect(theme.brightness, Brightness.dark);
        expect(theme.colorScheme.brightness, Brightness.dark);
      });

      test('should configure scaffold background color', () {
        expect(theme.scaffoldBackgroundColor, theme.colorScheme.surface);
      });

      test('should configure app bar theme', () {
        expect(theme.appBarTheme.elevation, 0);
        expect(theme.appBarTheme.scrolledUnderElevation, 0);
        expect(theme.appBarTheme.backgroundColor, isNotNull);
        expect(theme.appBarTheme.foregroundColor, isNotNull);
      });
    });

    group('Light Theme', () {
      final theme = AppTheme.lightTheme;

      test('should use light brightness', () {
        expect(theme.brightness, Brightness.light);
        expect(theme.colorScheme.brightness, Brightness.light);
      });

      test('should configure scaffold background color', () {
        expect(theme.scaffoldBackgroundColor, theme.colorScheme.surface);
      });

      test('should configure app bar theme', () {
        expect(theme.appBarTheme.elevation, 0);
        expect(theme.appBarTheme.scrolledUnderElevation, 0);
        expect(theme.appBarTheme.backgroundColor, isNotNull);
        expect(theme.appBarTheme.foregroundColor, isNotNull);
      });
    });

    test('should configure input decoration theme', () {
      for (final theme in [AppTheme.darkTheme, AppTheme.lightTheme]) {
        expect(theme.inputDecorationTheme.filled, isTrue);
        expect(theme.inputDecorationTheme.border, isA<OutlineInputBorder>());
        expect(
          theme.inputDecorationTheme.focusedBorder,
          isA<OutlineInputBorder>(),
        );
        expect(
          theme.inputDecorationTheme.errorBorder,
          isA<OutlineInputBorder>(),
        );
      }
    });

    test('should configure elevated button theme', () {
      for (final theme in [AppTheme.darkTheme, AppTheme.lightTheme]) {
        expect(theme.elevatedButtonTheme.style, isNotNull);
      }
    });

    test('should configure outlined button theme', () {
      for (final theme in [AppTheme.darkTheme, AppTheme.lightTheme]) {
        expect(theme.outlinedButtonTheme.style, isNotNull);
      }
    });

    test('should configure dialog theme', () {
      for (final theme in [AppTheme.darkTheme, AppTheme.lightTheme]) {
        expect(theme.dialogTheme.shape, isA<RoundedRectangleBorder>());
        expect(theme.dialogTheme.elevation, 0);
      }
    });

    test('should configure bottom sheet theme', () {
      for (final theme in [AppTheme.darkTheme, AppTheme.lightTheme]) {
        expect(theme.bottomSheetTheme.shape, isA<RoundedRectangleBorder>());
        expect(theme.bottomSheetTheme.elevation, 0);
      }
    });

    test('should configure floating snack bar behavior', () {
      for (final theme in [AppTheme.darkTheme, AppTheme.lightTheme]) {
        expect(theme.snackBarTheme.behavior, SnackBarBehavior.floating);
      }
    });

    test('should use NoTransitionBuilder on Android and iOS', () {
      for (final theme in [AppTheme.darkTheme, AppTheme.lightTheme]) {
        expect(
          theme.pageTransitionsTheme.builders[TargetPlatform.android],
          isA<NoTransitionBuilder>(),
        );

        expect(
          theme.pageTransitionsTheme.builders[TargetPlatform.iOS],
          isA<NoTransitionBuilder>(),
        );
      }
    });
  });

  group('NoTransitionBuilder', () {
    test('should return the original child without transition', () {
      const builder = NoTransitionBuilder();
      const child = Text('Movix');

      final result = builder.buildTransitions(
        MaterialPageRoute<void>(builder: (_) => child),
        _TestBuildContext(),
        const AlwaysStoppedAnimation<double>(1),
        const AlwaysStoppedAnimation<double>(0),
        child,
      );

      expect(result, same(child));
    });
  });
}

class _TestBuildContext implements BuildContext {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
