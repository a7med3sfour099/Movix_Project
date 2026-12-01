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
  showModalBottomSheet<void>(
    context: context,
    backgroundColor: AppColors.quaternary,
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
                      ? const Icon(Symbols.check, color: AppColors.primary)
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
