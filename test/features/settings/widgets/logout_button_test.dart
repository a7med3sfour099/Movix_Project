import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:movixapp/features/settings/widgets/logout_button.dart';
import 'package:movixapp/l10n/app_localizations.dart';

void main() {
Widget createWidget({VoidCallback? onPressed}) {
  return MaterialApp(
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    locale: const Locale('en'),
    home: Scaffold(
      body: Center(child: LogoutButton(onPressed: onPressed)),
    ),
  );
}

  group('LogoutButton', () {
testWidgets('displays the logout text', (tester) async {
  await tester.pumpWidget(createWidget());

  expect(find.text('Log Out'), findsOneWidget);
});

    testWidgets('displays an OutlinedButton', (tester) async {
      await tester.pumpWidget(createWidget());

      expect(find.byType(OutlinedButton), findsOneWidget);
    });

    testWidgets('calls onPressed when tapped', (tester) async {
      bool wasPressed = false;

      await tester.pumpWidget(createWidget(onPressed: () => wasPressed = true));

      await tester.tap(find.byType(OutlinedButton));

      expect(wasPressed, isTrue);
    });

    testWidgets('does not trigger callback when onPressed is null', (
      tester,
    ) async {
      await tester.pumpWidget(createWidget());

      final button = tester.widget<OutlinedButton>(find.byType(OutlinedButton));

      expect(button.onPressed, isNull);
    });
  });
}
