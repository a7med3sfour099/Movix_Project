import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:movixapp/features/calendar/widgets/reminder_type_card.dart';

void main() {
  testWidgets('shows title and responds to taps', (tester) async {
    var tapped = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ReminderTypeCard(
            icon: Icons.movie,
            title: 'Movie',
            isSelected: true,
            onTap: () => tapped = true,
          ),
        ),
      ),
    );

    expect(find.text('Movie'), findsOneWidget);
    expect(find.byIcon(Icons.movie), findsOneWidget);
    await tester.tap(find.text('Movie'));

    expect(tapped, isTrue);
  });
}
