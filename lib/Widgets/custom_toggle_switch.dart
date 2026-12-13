
import 'package:flutter/material.dart';
import 'package:movixapp/core/constants/app_colors.dart';

class AppToggleSwitch extends StatelessWidget {
  const AppToggleSwitch({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final bool value;
  final ValueChanged<bool> onChanged;

  static const double _width = 32.5;
  static const double _height = 17.84;
  static const double _knob = 12.5;
  static const double _padding = (_height - _knob) / 2;

  @override
  Widget build(BuildContext context) {
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final activeColor =
        isDark ? AppColors.primary : LightColors.primary;

    final inactiveColor = isDark
        ? const Color(0xFF78958E).withValues(alpha: 0.4)
        : LightColors.tertiary.withValues(alpha: 0.4);

    final knobColor =
        isDark ? const Color(0xFF061614) : Colors.white;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => onChanged(!value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeInOut,
        width: _width,
        height: _height,
        decoration: BoxDecoration(
          color: value ? activeColor : inactiveColor,
          borderRadius: BorderRadius.circular(_height),
        ),
        child: AnimatedAlign(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeInOut,
          alignment: value
              ? (isRtl ? Alignment.centerLeft : Alignment.centerRight)
              : (isRtl ? Alignment.centerRight : Alignment.centerLeft),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: _padding),
            child: Container(
              width: _knob,
              height: _knob,
              decoration: BoxDecoration(
                color: knobColor,
                shape: BoxShape.circle,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
