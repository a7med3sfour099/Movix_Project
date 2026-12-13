
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:movixapp/Widgets/custom_text.dart';
import 'package:movixapp/core/constants/app_colors.dart';

class CalendarMonthCard extends StatelessWidget {
  final DateTime currentMonth;
  final DateTime selectedDate;
  final Set<int> reminderDays;
  final ValueChanged<DateTime> onSelectDate;
  final VoidCallback onPreviousMonth;
  final VoidCallback onNextMonth;

  const CalendarMonthCard({
    super.key,
    required this.currentMonth,
    required this.selectedDate,
    required this.reminderDays,
    required this.onSelectDate,
    required this.onPreviousMonth,
    required this.onNextMonth,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final textColor = theme.colorScheme.onSurface;
    final primaryColor = theme.colorScheme.primary;

    final cardBackground = isDark
        ? AppColors.inputSurface
        : LightColors.quaternary;

    final cardBorder = isDark
        ? AppColors.border
        : LightColors.border;

    final secondaryTextColor = isDark
        ? AppColors.tertiary
        : LightColors.mutedText;

    final inactiveDayColor = isDark
        ? AppColors.subtleBorder
        : LightColors.disabledText;

    final navigationBackground = isDark
        ? AppColors.cardSurface
        : LightColors.inputSurface;

    final materialLocalizations = MaterialLocalizations.of(context);

    final monthName = materialLocalizations.formatMonthYear(currentMonth);
    final yearName = '${currentMonth.year}';

    final weekDays = materialLocalizations.narrowWeekdays;
    final firstDayOfWeek = materialLocalizations.firstDayOfWeekIndex;

    final firstDayOfMonth = DateTime(
      currentMonth.year,
      currentMonth.month,
      1,
    );

    final daysInMonth = DateTime(
      currentMonth.year,
      currentMonth.month + 1,
      0,
    ).day;

    final startingWeekday =
        (firstDayOfMonth.weekday - 1 - firstDayOfWeek) % 7;

    final prevMonthDays = DateTime(
      currentMonth.year,
      currentMonth.month,
      0,
    ).day;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardBackground,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CustomText(
                    text: monthName,
                    size: 18,
                    weight: FontWeight.bold,
                    color: textColor,
                  ),
                  const Gap(2),
                  CustomText(
                    text: yearName,
                    size: 18,
                    weight: FontWeight.bold,
                    color: textColor,
                  ),
                ],
              ),
              Row(
                children: [
                  _navButton(
                    icon: Icons.chevron_left_rounded,
                    onTap: onPreviousMonth,
                    backgroundColor: navigationBackground,
                    iconColor: secondaryTextColor,
                  ),
                  const Gap(8),
                  _navButton(
                    icon: Icons.chevron_right_rounded,
                    onTap: onNextMonth,
                    backgroundColor: navigationBackground,
                    iconColor: secondaryTextColor,
                  ),
                ],
              ),
            ],
          ),
          const Gap(16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: List.generate(7, (index) {
              final dayIndex = (firstDayOfWeek + index) % 7;

              return SizedBox(
                width: 32,
                child: CustomText(
                  text: weekDays[dayIndex],
                  size: 13,
                  weight: FontWeight.w600,
                  color: secondaryTextColor,
                  textAlign: TextAlign.center,
                ),
              );
            }),
          ),
          const Gap(12),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: 35,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              mainAxisSpacing: 8,
              crossAxisSpacing: 4,
            ),
            itemBuilder: (context, index) {
              int dayNumber;
              bool isCurrentMonth = true;

              if (index < startingWeekday) {
                dayNumber = prevMonthDays - (startingWeekday - 1 - index);
                isCurrentMonth = false;
              } else if (index >= startingWeekday + daysInMonth) {
                dayNumber = index - (startingWeekday + daysInMonth) + 1;
                isCurrentMonth = false;
              } else {
                dayNumber = index - startingWeekday + 1;
              }

              final date = DateTime(
                currentMonth.year,
                currentMonth.month,
                dayNumber,
              );

              final isSelected =
                  isCurrentMonth &&
                  selectedDate.year == currentMonth.year &&
                  selectedDate.month == currentMonth.month &&
                  selectedDate.day == dayNumber;

              final hasDot =
                  isCurrentMonth && reminderDays.contains(dayNumber);

              return GestureDetector(
                onTap: () {
                  if (isCurrentMonth) {
                    onSelectDate(date);
                  }
                },
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 32,
                      height: 32,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.transparent,
                        border: isSelected
                            ? Border.all(
                                color: primaryColor,
                                width: 2,
                              )
                            : null,
                      ),
                      child: CustomText(
                        text: '$dayNumber',
                        size: 14,
                        weight: isSelected
                            ? FontWeight.bold
                            : FontWeight.w500,
                        color: !isCurrentMonth
                            ? inactiveDayColor
                            : (isSelected ? primaryColor : textColor),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    const Gap(2),
                    if (hasDot)
                      Container(
                        width: 4,
                        height: 4,
                        decoration: BoxDecoration(
                          color: primaryColor,
                          shape: BoxShape.circle,
                        ),
                      )
                    else
                      const SizedBox(height: 4),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _navButton({
    required IconData icon,
    required VoidCallback onTap,
    required Color backgroundColor,
    required Color iconColor,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(
          icon,
          color: iconColor,
          size: 20,
        ),
      ),
    );
  }
}
