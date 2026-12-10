import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:movixapp/features/calendar/data/reminder_item.dart';
import 'package:movixapp/features/calendar/widgets/reminder_card_widget.dart';
import 'package:movixapp/l10n/app_localizations.dart';

import '../../../helpers/test_app.dart';

void main() {
  final reminder = ReminderItem(
    id: '1',
    category: 'MOVIE PREMIERE',
    title: 'Example Movie',
    subtitle: 'Scheduled Premiere',
    time: '8:30 PM',
    posterUrl: '',
    date: DateTime(2026, 12, 4),
    repeat: 'weekly',
  );

  testWidgets('shows reminder details, repeat label, and enabled switch', (
    tester,
  ) async {
    await tester.pumpWidget(
      buildTestApp(
        child: ReminderCardWidget(
          item: reminder,
          onToggle: _ignoreToggle,
          onDelete: _noop,
          onEdit: _noop,
        ),
      ),
    );

    final context = tester.element(find.byType(ReminderCardWidget));
    final l10n = AppLocalizations.of(context)!;

    expect(find.text(l10n.moviePremiere), findsOneWidget);
    expect(find.text('Example Movie'), findsOneWidget);
    expect(find.text(l10n.scheduledPremiere), findsOneWidget);
    expect(find.text('8:30 PM'), findsOneWidget);
    expect(find.text(l10n.weekly), findsOneWidget);
    expect(tester.widget<Switch>(find.byType(Switch)).value, isTrue);
  });

  testWidgets('calls toggle and edit callbacks', (tester) async {
    var enabled = true;
    var edited = false;

    await tester.pumpWidget(
      buildTestApp(
        child: ReminderCardWidget(
          item: reminder,
          onToggle: (value) => enabled = value,
          onDelete: _noop,
          onEdit: () => edited = true,
        ),
      ),
    );

    await tester.tap(find.byType(Switch));
    await tester.tap(find.byIcon(Symbols.edit));

    expect(enabled, isFalse);
    expect(edited, isTrue);
  });
}

void _noop() {}

void _ignoreToggle(bool value) {}
