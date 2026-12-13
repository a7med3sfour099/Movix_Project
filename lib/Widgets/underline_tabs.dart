import 'package:flutter/material.dart';
import 'package:movixapp/core/constants/app_colors.dart';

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
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final borderColor = isDark ? AppColors.border : LightColors.border;

    return Container(
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: borderColor)),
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
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    final selected = index == selectedIndex;
    final count = counts == null ? null : counts![index];

    final unselectedTextColor = colorScheme.onSurfaceVariant;

    final countBackgroundColor = isDark
        ? AppColors.quaternary
        : LightColors.cardSurface.withValues(alpha: 0.55);

    final countTextColor = colorScheme.onSurfaceVariant;

    return InkWell(
      onTap: () => onTap(index),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: selected ? colorScheme.primary : Colors.transparent,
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
                  color: selected ? colorScheme.primary : unselectedTextColor,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            if (count != null) ...[
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: countBackgroundColor,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '$count',
                  style: TextStyle(
                    color: countTextColor,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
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
