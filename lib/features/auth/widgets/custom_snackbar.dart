
import 'package:flutter/material.dart';
import 'package:movixapp/core/constants/app_colors.dart';

void showCustomSnackBar(
  BuildContext context, {
  required String message,
  bool isError = false,
}) {
  final isDark = Theme.of(context).brightness == Brightness.dark;

  final backgroundColor = isError
      ? Colors.redAccent
      : Theme.of(context).colorScheme.primary;

  final textColor = isError
      ? Colors.white
      : isDark
          ? AppColors.background
          : Colors.white;

  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(
        message,
        style: TextStyle(
          color: textColor,
          fontWeight: FontWeight.w600,
        ),
      ),
      backgroundColor: backgroundColor,
      behavior: SnackBarBehavior.floating,
      duration: const Duration(seconds: 3),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
    ),
  );
}
