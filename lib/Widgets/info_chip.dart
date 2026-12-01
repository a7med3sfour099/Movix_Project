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
    final color = highlight ? AppColors.primary : AppColors.secondary;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: highlight ? const Color(0x224FE4A6) : AppColors.quaternary,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: highlight ? AppColors.primary : AppColors.border,
        ),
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
