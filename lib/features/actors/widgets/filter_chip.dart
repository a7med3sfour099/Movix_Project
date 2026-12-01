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
    final textColor = selected ? AppColors.darkSurface : AppColors.disabledText;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : AppColors.quaternary,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: highlighted ? AppColors.primary : AppColors.subtleBorder,
          ),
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
