
import 'package:flutter/material.dart';
import 'package:movixapp/core/constants/app_colors.dart';

// Small rounded label with an optional highlight style.
class InfoChip extends StatelessWidget {
  final String text;
  final IconData? icon;
  final bool highlight;
  final double fontSize;

  const InfoChip({
    super.key,
    required this.text,
    this.icon,
    this.highlight = false,
    this.fontSize = 13,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryColor = Theme.of(context).colorScheme.primary;

    final color = highlight
        ? primaryColor
        : isDark
            ? AppColors.secondary
            : LightColors.secondary;

    final backgroundColor = highlight
        ? primaryColor.withValues(alpha: 0.13)
        : isDark
            ? AppColors.quaternary
            : LightColors.inputSurface;

    final borderColor = highlight
        ? primaryColor
        : isDark
            ? AppColors.border
            : LightColors.border;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: fontSize + 2, color: color),
            const SizedBox(width: 4),
          ],
          Text(
            text,
            style: TextStyle(
              color: color,
              fontSize: fontSize,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
