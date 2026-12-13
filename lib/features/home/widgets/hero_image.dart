
import 'package:flutter/material.dart';
import 'package:movixapp/core/constants/app_colors.dart';

class HeroImage extends StatelessWidget {
  final String? url;

  const HeroImage({super.key, required this.url});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final backgroundColor = isDark
        ? AppColors.quaternary
        : LightColors.inputSurface;

    final placeholder = ColoredBox(color: backgroundColor);

    if (url == null) return placeholder;

    return Image.network(
      url!,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stack) => placeholder,
    );
  }
}
