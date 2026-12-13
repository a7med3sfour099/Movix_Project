
import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:movixapp/Widgets/info_chip.dart';
import 'package:movixapp/core/constants/app_colors.dart';
import 'package:movixapp/l10n/app_localizations.dart';

// Shows the Known Aliases card when there are aliases to display.
class AliasesCard extends StatelessWidget {
  final List<String> aliases;
  final int maxItems;

  const AliasesCard({super.key, required this.aliases, this.maxItems = 8});

  @override
  Widget build(BuildContext context) {
    if (aliases.isEmpty) return const SizedBox.shrink();

    final l10n = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final cardColor = isDark
        ? const Color(0xFF0C1A16)
        : LightColors.background;

    final textColor = isDark
        ? Colors.white
        : LightColors.secondary;

    final iconColor = Theme.of(context).colorScheme.primary;

    final borderColor = isDark
        ? AppColors.border
        : LightColors.border;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Symbols.badge, color: iconColor),
              const SizedBox(width: 10),
              Text(
                l10n.knownAliases,
                style: TextStyle(
                  color: textColor,
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final name in aliases.take(maxItems))
                InfoChip(text: name, fontSize: 15),
            ],
          ),
        ],
      ),
    );
  }
}
