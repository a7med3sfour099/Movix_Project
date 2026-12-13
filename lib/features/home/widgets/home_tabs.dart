import 'package:flutter/material.dart';
import 'package:movixapp/core/constants/app_colors.dart';

class HomeTabs extends StatelessWidget {
  final List<String> tabs;
  final int selectedIndex;
  final ValueChanged<int> onTap;

  const HomeTabs({
    super.key,
    required this.tabs,
    required this.selectedIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: List.generate(tabs.length, (index) {
          return Padding(
            padding: const EdgeInsetsDirectional.only(end: 10),
            child: _buildTab(context, index),
          );
        }),
      ),
    );
  }

  Widget _buildTab(BuildContext context, int index) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isSelected = index == selectedIndex;
    final isDark = theme.brightness == Brightness.dark;

    final unselectedColor = isDark
        ? AppColors.quaternary
        : LightColors.cardSurface.withValues(alpha: 0.55);

    final unselectedTextColor = colorScheme.onSurfaceVariant;

    return InkWell(
      onTap: () => onTap(index),
      borderRadius: BorderRadius.circular(20),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? colorScheme.primary : unselectedColor,
          borderRadius: BorderRadius.circular(20),
          border: isSelected
              ? null
              : Border.all(color: colorScheme.outlineVariant, width: 0.8),
        ),
        child: Text(
          tabs[index],
          style: TextStyle(
            color: isSelected ? colorScheme.onPrimary : unselectedTextColor,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
