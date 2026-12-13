
import 'package:flutter/material.dart';
import 'package:movixapp/Widgets/custom_text.dart';
import 'package:movixapp/core/constants/app_colors.dart';

class ActorsFilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final bool highlighted;
  final IconData? icon;
  final VoidCallback onTap;

  const ActorsFilterChip({
    super.key,
    required this.label,
    required this.onTap,
    this.selected = false,
    this.highlighted = false,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final primaryColor = Theme.of(context).colorScheme.primary;

    final backgroundColor = selected
        ? primaryColor
        : isDark
            ? AppColors.quaternary
            : LightColors.inputSurface;

    final textColor = selected
        ? isDark
            ? AppColors.darkSurface
            : Colors.white
        : isDark
            ? AppColors.disabledText
            : LightColors.secondary;

    final borderColor = highlighted
        ? primaryColor
        : isDark
            ? AppColors.subtleBorder
            : LightColors.subtleBorder;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: borderColor),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 16, color: textColor),
              const SizedBox(width: 6),
            ],
            CustomText(
              text: label,
              color: textColor,
              size: 13,
              weight: FontWeight.w600,
            ),
          ],
        ),
      ),
    );
  }
}
