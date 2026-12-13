
import 'package:flutter/material.dart';
import 'package:movixapp/core/constants/app_colors.dart';
import 'package:material_symbols_icons/symbols.dart';

class PersonAvatar extends StatelessWidget {
  final String name;
  final String? subtitle;
  final String? image;
  final VoidCallback? onTap;

  const PersonAvatar({
    super.key,
    required this.name,
    this.subtitle,
    this.image,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final textColor = theme.colorScheme.onSurface;

    final placeholder = ColoredBox(
      color: isDark ? AppColors.quaternary : LightColors.inputSurface,
      child: Center(
        child: Icon(
          Symbols.person,
          color: isDark
              ? AppColors.subtleBorder
              : LightColors.tertiary,
          size: 36,
        ),
      ),
    );

    final link = image;

    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 92),
            child: AspectRatio(
              aspectRatio: 1,
              child: Container(
                padding: const EdgeInsets.all(2),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isDark
                        ? AppColors.border
                        : LightColors.border,
                    width: 2,
                  ),
                ),
                child: ClipOval(
                  child: link == null
                      ? placeholder
                      : Image.network(
                          link,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stack) =>
                              placeholder,
                        ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            name,
            maxLines: 2,
            textAlign: TextAlign.center,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: textColor,
              fontSize: 15,
              fontWeight: FontWeight.w600,
              height: 1.2,
            ),
          ),
          if (subtitle != null && subtitle!.isNotEmpty) ...[
            const SizedBox(height: 2),
            Text(
              subtitle!,
              maxLines: 1,
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: isDark
                    ? AppColors.tertiary
                    : LightColors.tertiary,
                fontSize: 12,
                height: 1.2,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
