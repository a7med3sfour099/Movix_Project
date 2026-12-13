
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
            child: buildTab(context, index),
          );
        }),
      ),
    );
  }

  Widget buildTab(BuildContext context, int index) {
    final isSelected = index == selectedIndex;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final selectedColor = Theme.of(context).colorScheme.primary;

    final unselectedColor = isDark
        ? AppColors.quaternary
        : LightColors.inputSurface;

    final selectedTextColor = Theme.of(context).colorScheme.onPrimary;

    final unselectedTextColor = isDark
        ? AppColors.secondary.withValues(alpha: 0.6)
        : LightColors.secondary.withValues(alpha: 0.7);

    return InkWell(
      onTap: () => onTap(index),
      borderRadius: BorderRadius.circular(20),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(
          horizontal: 25,
          vertical: 10,
        ),
        decoration: BoxDecoration(
          color: isSelected ? selectedColor : unselectedColor,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          tabs[index],
          style: TextStyle(
            color: isSelected
                ? selectedTextColor
                : unselectedTextColor,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
