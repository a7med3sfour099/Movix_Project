
import 'package:flutter/material.dart';
import 'package:movixapp/core/constants/app_colors.dart';

class AboutCard extends StatelessWidget {
  const AboutCard({
    super.key,
    this.icon,
    this.leadingText,
    required this.title,
    required this.content,
  });

  final IconData? icon;
  final String? leadingText;
  final String title;
  final String content;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF182120) : LightColors.quaternary,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark
              ? const Color.fromRGBO(60, 74, 66, 0.3)
              : LightColors.border,
          width: 1,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: isDark
                  ? const Color(0xFF2D3735)
                  : LightColors.inputSurface,
              borderRadius: BorderRadius.circular(8),
            ),
            child: leadingText != null
                ? Center(
                    child: Text(
                      leadingText!,
                      style: TextStyle(
                        color: theme.colorScheme.primary,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        fontFamily: 'JakartaSans',
                      ),
                    ),
                  )
                : Icon(
                    icon,
                    size: 18,
                    color: theme.colorScheme.primary,
                  ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title.toUpperCase(),
                  style: TextStyle(
                    color: theme.colorScheme.primary,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.5,
                    height: 1.2,
                    fontFamily: 'JakartaSans',
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  content,
                  style: TextStyle(
                    color: isDark
                        ? const Color(0xFFBBCABF)
                        : LightColors.secondary,
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                    height: 1.6,
                    fontFamily: 'JakartaSans',
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
