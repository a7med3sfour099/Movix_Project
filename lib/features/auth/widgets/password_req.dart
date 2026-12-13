
import 'package:flutter/material.dart';
import 'package:movixapp/Widgets/custom_text.dart';
import 'package:movixapp/core/constants/app_colors.dart';

class PasswordRequirement extends StatelessWidget {
  const PasswordRequirement({
    super.key,
    required this.text,
    this.isChecked = false,
  });

  final String text;
  final bool isChecked;

  @override
  Widget build(BuildContext context) {
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final primaryColor = Theme.of(context).colorScheme.primary;
    final textColor = Theme.of(context).colorScheme.onSurface;
    final checkColor = isDark ? AppColors.background : Colors.white;
    final borderColor = isDark
        ? AppColors.secondary
        : LightColors.tertiary;

    return Padding(
      padding: const EdgeInsetsDirectional.only(start: 4),
      child: Row(
        children: [
          Transform.scale(
            scale: 0.9,
            child: Checkbox(
              value: isChecked,
              shape: const CircleBorder(),
              onChanged: (value) {},
              activeColor: primaryColor,
              checkColor: checkColor,
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              visualDensity: VisualDensity.compact,
              side: BorderSide(
                color: borderColor,
                width: 1.5,
              ),
            ),
          ),
          Expanded(
            child: CustomText(
              text: text,
              color: textColor,
              size: isArabic ? 15 : 12,
              textAlign: TextAlign.start,
              maxLines: 2,
              overflow: TextOverflow.visible,
            ),
          ),
        ],
      ),
    );
  }
}
