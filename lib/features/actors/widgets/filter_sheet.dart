
import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:movixapp/Widgets/custom_text.dart';
import 'package:movixapp/core/constants/app_colors.dart';

void showFilterSheet<T>({
  required BuildContext context,
  required String title,
  required Map<T, String> options,
  required T selected,
  required ValueChanged<T> onSelected,
}) {
  final isDark = Theme.of(context).brightness == Brightness.dark;

  final backgroundColor =
      isDark ? AppColors.quaternary : LightColors.inputSurface;

  final primaryColor = Theme.of(context).colorScheme.primary;

  showModalBottomSheet<void>(
    context: context,
    backgroundColor: backgroundColor,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (sheetContext) {
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CustomText(
                text: title,
                size: 16,
                weight: FontWeight.w800,
                textAlign: TextAlign.start,
              ),
              const SizedBox(height: 8),
              for (final entry in options.entries)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: CustomText(
                    text: entry.value,
                    textAlign: TextAlign.start,
                  ),
                  trailing: entry.key == selected
                      ? Icon(Symbols.check, color: primaryColor)
                      : null,
                  onTap: () {
                    Navigator.pop(sheetContext);
                    onSelected(entry.key);
                  },
                ),
            ],
          ),
        ),
      );
    },
  );
}
