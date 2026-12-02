import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:movixapp/Widgets/custom_text.dart';
import 'package:movixapp/core/constants/app_colors.dart';
import 'package:movixapp/features/calendar/cubit/calendar_cubit.dart';
import 'package:movixapp/features/calendar/data/reminder_item.dart';
import 'package:movixapp/features/calendar/views/add_reminder_view.dart';
import 'package:movixapp/features/calendar/widgets/reminder_card_widget.dart';

class ReminderListSection extends StatelessWidget {
  final List<ReminderItem> reminders;
  final CalendarCubit cubit;

  const ReminderListSection({
    super.key,
    required this.reminders,
    required this.cubit,
  });

  String _formatDateHeader(DateTime date) {
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    const weekDaysFull = [
      'Sunday',
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
    ];

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final tomorrow = today.add(const Duration(days: 1));
    final target = DateTime(date.year, date.month, date.day);

    final monthName = months[date.month - 1];
    final dayStr = '$monthName ${date.day}';

    if (target.isAtSameMomentAs(today)) {
      return 'Today • $dayStr';
    } else if (target.isAtSameMomentAs(tomorrow)) {
      return 'Tomorrow • $dayStr';
    } else {
      final dayOfWeek = weekDaysFull[date.weekday % 7];
      return '$dayOfWeek • $dayStr';
    }
  }

  @override
  Widget build(BuildContext context) {
    if (reminders.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 32),
        child: Center(
          child: CustomText(
            text: 'No reminders scheduled yet',
            size: 14,
            color: AppColors.subtleText,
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
        final headerText = _formatDateHeader(date);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CustomText(
              text: headerText,
              size: 18,
              weight: FontWeight.bold,
              color: Colors.white,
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
                  onToggle: (value) => cubit.setReminderEnabled(item.id, value),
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
