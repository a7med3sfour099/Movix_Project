import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:movixapp/features/auth/widgets/password_check_list.dart';
import 'package:movixapp/l10n/app_localizations.dart';

void main() {
  Widget createWidget(String password) {
    return MaterialApp(
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: PasswordChecklist(password: password)),
    );
  }

  group('PasswordChecklist', () {
    testWidgets('displays all four password requirements', (tester) async {
      await tester.pumpWidget(createWidget(''));

      expect(find.text('At least 8 characters'), findsOneWidget);
      expect(find.text('At least one uppercase letter'), findsOneWidget);
      expect(find.text('At least one lowercase letter'), findsOneWidget);
      expect(
        find.text('At least one number and one special character'),
        findsOneWidget,
      );
    });

    testWidgets('checks all requirements for a valid password', (tester) async {
      await tester.pumpWidget(createWidget('Movix123!'));

      final checkboxes = tester.widgetList<Checkbox>(find.byType(Checkbox));

      expect(checkboxes.length, 4);
      expect(checkboxes.every((checkbox) => checkbox.value == true), isTrue);
    });

    testWidgets(
      'checks only matching requirements for short lowercase password',
      (tester) async {
        await tester.pumpWidget(createWidget('abc'));

        final checkboxes = tester
            .widgetList<Checkbox>(find.byType(Checkbox))
            .toList();

        expect(checkboxes[0].value, isFalse);
        expect(checkboxes[1].value, isFalse);
        expect(checkboxes[2].value, isTrue);
        expect(checkboxes[3].value, isFalse);
      },
    );

    testWidgets('checks uppercase and lowercase independently', (tester) async {
      await tester.pumpWidget(createWidget('Abcdefgh'));

      final checkboxes = tester
          .widgetList<Checkbox>(find.byType(Checkbox))
          .toList();

      expect(checkboxes[0].value, isTrue);
      expect(checkboxes[1].value, isTrue);
      expect(checkboxes[2].value, isTrue);
      expect(checkboxes[3].value, isFalse);
    });

    testWidgets(
      'does not check number and special requirement if one is missing',
      (tester) async {
        await tester.pumpWidget(createWidget('Movix123'));

        final checkboxes = tester
            .widgetList<Checkbox>(find.byType(Checkbox))
            .toList();

        expect(checkboxes[3].value, isFalse);
      },
    );
  });
}
