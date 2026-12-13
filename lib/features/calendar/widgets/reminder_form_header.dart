
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:movixapp/Widgets/custom_text.dart';
import 'package:movixapp/core/constants/app_colors.dart';
import 'package:movixapp/l10n/app_localizations.dart';

class ReminderFormHeader extends StatelessWidget {
  final bool isEditing;

  const ReminderFormHeader({super.key, required this.isEditing});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final textColor = theme.colorScheme.onSurface;

    final subtitleColor = isDark
        ? AppColors.subtleText
        : LightColors.subtleText;

    final closeBackground = isDark
        ? AppColors.cardSurface
        : LightColors.inputSurface;

    final closeIconColor = isDark
        ? AppColors.mutedText
        : LightColors.tertiary;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CustomText(
              text: isEditing ? l10n.editReminder : l10n.appReminder,
              size: 22,
              weight: FontWeight.bold,
              color: textColor,
            ),
            const Gap(4),
            CustomText(
              text: l10n.scheduleAlertsDescription,
              size: 13,
              color: subtitleColor,
            ),
          ],
        ),
        InkWell(
          onTap: () => Navigator.of(context).pop(),
          borderRadius: BorderRadius.circular(20),
          child: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: closeBackground,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Symbols.close,
              color: closeIconColor,
              size: 20,
            ),
          ),
        ),
      ],
    );
  }
}
