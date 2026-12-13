
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:movixapp/Widgets/custom_text.dart';
import 'package:movixapp/core/constants/app_colors.dart';
import 'package:movixapp/features/calendar/cubit/calendar_cubit.dart';
import 'package:movixapp/features/calendar/data/reminder_item.dart';
import 'package:movixapp/features/calendar/views/add_reminder_view.dart';
import 'package:movixapp/features/calendar/widgets/reminder_card_widget.dart';
import 'package:movixapp/l10n/app_localizations.dart';

class ReminderListSection extends StatelessWidget {
  final List<ReminderItem> reminders;
  final CalendarCubit cubit;

  const ReminderListSection({
    super.key,
    required this.reminders,
    required this.cubit,
  });

  String _formatDateHeader(BuildContext context, DateTime date) {
    final l10n = AppLocalizations.of(context)!;
    final materialLocalizations = MaterialLocalizations.of(context);

    final now = DateTime.now();
    final today = DateUtils.dateOnly(now);
    final tomorrow = today.add(const Duration(days: 1));
    final target = DateUtils.dateOnly(date);

    final formattedDate = materialLocalizations.formatMediumDate(date);

    if (target == today) {
      return '${l10n.today} • $formattedDate';
    } else if (target == tomorrow) {
      return '${l10n.tomorrow} • $formattedDate';
    } else {
      return materialLocalizations.formatFullDate(date);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    final textColor = theme.colorScheme.onSurface;

    final secondaryTextColor =
        theme.brightness == Brightness.dark
            ? AppColors.subtleText
            : LightColors.subtleText;

    if (reminders.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 32),
        child: Center(
          child: CustomText(
            text: l10n.noRemindersScheduled,
            size: 14,
            color: secondaryTextColor,
          ),
        ),
      );
    }

    final sortedReminders = List<ReminderItem>.from(reminders)
      ..sort((a, b) => a.date.compareTo(b.date));

    final Map<String, List<ReminderItem>> grouped = {};

    for (final item in sortedReminders) {
      final key = '${item.date.year}-${item.date.month}-${item.date.day}';
      grouped.putIfAbsent(key, () => []).add(item);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: grouped.entries.map((entry) {
        final items = entry.value;
        final date = items.first.date;
        final headerText = _formatDateHeader(context, date);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CustomText(
              text: headerText,
              size: 18,
              weight: FontWeight.bold,
              color: textColor,
            ),
            const Gap(12),
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: items.length,
              separatorBuilder: (context, index) => const Gap(12),
              itemBuilder: (context, index) {
                final item = items[index];

                return ReminderCardWidget(
                  item: item,
                  onToggle: (value) =>
                      cubit.setReminderEnabled(item.id, value),
                  onDelete: () => cubit.removeReminder(item.id),
                  onEdit: () {
                    showModalBottomSheet(
                      context: context,
                      isScrollControlled: true,
                      backgroundColor: Colors.transparent,
                      builder: (_) => AddReminderView(
                        calendarCubit: cubit,
                        initialItem: item,
                      ),
                    );
                  },
                );
              },
            ),
            const Gap(20),
          ],
        );
      }).toList(),
    );
  }
}
