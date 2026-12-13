
import 'package:flutter/material.dart';
import 'package:movixapp/core/constants/app_colors.dart';

// Tabs with a green underline and optional count pills next to labels.
class UnderlineTabs extends StatelessWidget {
  final List<String> tabs;
  final List<int?>? counts;
  final int selectedIndex;
  final ValueChanged<int> onTap;

  const UnderlineTabs({
    super.key,
    required this.tabs,
    required this.selectedIndex,
    required this.onTap,
    this.counts,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final borderColor = isDark
        ? AppColors.border
        : LightColors.border;

    return Container(
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: borderColor),
        ),
      ),
      child: Row(
        children: List.generate(
          tabs.length,
          (i) => Expanded(child: _tab(context, i)),
        ),
      ),
    );
  }

  Widget _tab(BuildContext context, int index) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final selected = index == selectedIndex;
    final count = counts == null ? null : counts![index];

    final primaryColor = Theme.of(context).colorScheme.primary;

    final unselectedTextColor = isDark
        ? AppColors.mutedText
        : LightColors.mutedText;

    final countBackgroundColor = isDark
        ? AppColors.quaternary
        : LightColors.inputSurface;

    final countTextColor = isDark
        ? AppColors.secondary
        : LightColors.secondary;

    return InkWell(
      onTap: () => onTap(index),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: selected ? primaryColor : Colors.transparent,
              width: 2.5,
            ),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: Text(
                tabs[index],
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: selected ? primaryColor : unselectedTextColor,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            if (count != null) ...[
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 2,
                ),
                decoration: BoxDecoration(
                  color: countBackgroundColor,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '$count',
                  style: TextStyle(
                    color: countTextColor,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
