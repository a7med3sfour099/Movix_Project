
import 'package:flutter/material.dart';
import 'package:movixapp/Widgets/custom_text.dart';
import 'package:movixapp/core/constants/app_colors.dart';

class SchedulePickerCard extends StatelessWidget {
  final String text;
  final bool isSelected;
  final VoidCallback onTap;

  const SchedulePickerCard({
    super.key,
    required this.text,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final backgroundColor = isDark
        ? AppColors.inputSurface
        : LightColors.quaternary;

    final borderColor = isSelected
        ? theme.colorScheme.primary
        : isDark
            ? AppColors.border
            : LightColors.border;

    final textColor = isSelected
        ? theme.colorScheme.primary
        : isDark
            ? AppColors.subtleText
            : LightColors.mutedText;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: borderColor,
            width: isSelected ? 1.5 : 1.0,
          ),
        ),
        child: Center(
          child: CustomText(
            text: text,
            size: 13,
            weight: FontWeight.w600,
            color: textColor,
          ),
        ),
      ),
    );
  }
}
