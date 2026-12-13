
import 'package:flutter/material.dart';
import 'package:movixapp/core/constants/app_colors.dart';

/// Displays actor info like age, birth date, and birthplace.
class StatBoxes extends StatelessWidget {
  final List<(String, String)> stats;

  const StatBoxes({super.key, required this.stats});

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final stat in stats) ...[
            Expanded(child: _box(context, stat.$1, stat.$2)),
            if (stat != stats.last) const SizedBox(width: 10),
          ],
        ],
      ),
    );
  }

  Widget _box(BuildContext context, String label, String value) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final backgroundColor = isDark
        ? AppColors.quaternary
        : LightColors.inputSurface;

    final borderColor = isDark
        ? AppColors.border
        : LightColors.border;

    final labelColor = isDark
        ? AppColors.mutedText
        : LightColors.mutedText;

    final valueColor = isDark
        ? Colors.white
        : LightColors.secondary;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 14),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            label,
            style: TextStyle(color: labelColor, fontSize: 15),
          ),
          const SizedBox(height: 4),
          Text(
            value.isEmpty ? '-' : value,
            textAlign: TextAlign.center,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: valueColor,
              fontSize: 18,
              fontWeight: FontWeight.w700,
              height: 1.2,
            ),
          ),
        ],
      ),
    );
  }
}
