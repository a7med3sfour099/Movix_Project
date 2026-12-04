import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:movixapp/Widgets/person_avatar.dart';

void main() {
  group('PersonAvatar', () {
    testWidgets('renders name and subtitle', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: PersonAvatar(
              name: 'Christopher Nolan',
              subtitle: 'Director',
            ),
          ),
        ),
      );

      expect(find.text('Christopher Nolan'), findsOneWidget);
      expect(find.text('Director'), findsOneWidget);
    });

    testWidgets('triggers onTap callback when tapped', (tester) async {
      bool tapped = false;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: PersonAvatar(
              name: 'Cillian Murphy',
              onTap: () => tapped = true,
            ),
          ),
        ),
      );

      await tester.tap(find.text('Cillian Murphy'));
      await tester.pump();

      expect(tapped, isTrue);
    });
  });
}
