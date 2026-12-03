
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:movixapp/features/splash/screens/splash_screen.dart';

void main() {
  group('SplashScreen tests', () {
    testWidgets('displays the splash screen', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: SplashScreen(
            next: Scaffold(
              body: Text('Home Screen'),
            ),
          ),
        ),
      );

      expect(find.byType(SplashScreen), findsOneWidget);
      expect(find.byType(Scaffold), findsOneWidget);
    });
  });
}
