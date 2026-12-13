
import 'package:flutter/material.dart';
import 'package:movixapp/core/constants/app_colors.dart';

class CustomCircularIcon extends StatelessWidget {
  const CustomCircularIcon({super.key, required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final firstCircle = isDark
        ? AppColors.stackBackground1
        : LightColors.inputSurface;
    final secondCircle = isDark
        ? AppColors.stackBackground2
        : LightColors.cardSurface;
    final thirdCircle = isDark
        ? AppColors.stackBackground3
        : LightColors.highLight;
    final iconColor = Theme.of(context).colorScheme.primary;

    return Stack(
      alignment: Alignment.center,
      children: [
        Container(
          width: 176,
          height: 176,
          decoration: BoxDecoration(
            color: firstCircle,
            shape: BoxShape.circle,
          ),
        ),
        Container(
          width: 128,
          height: 128,
          decoration: BoxDecoration(
            color: secondCircle,
            shape: BoxShape.circle,
          ),
        ),
        Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            color: thirdCircle,
            shape: BoxShape.circle,
          ),
        ),
        Icon(icon, size: 40, color: iconColor),
      ],
    );
  }
}
