import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:movixapp/Widgets/are_you_sure_dialog.dart';
import 'package:movixapp/Widgets/custom_text.dart';
import 'package:movixapp/core/constants/app_colors.dart';
import 'package:movixapp/features/calendar/data/reminder_item.dart';
import 'package:movixapp/l10n/app_localizations.dart';

class ReminderCardWidget extends StatelessWidget {
  final ReminderItem item;
  final ValueChanged<bool> onToggle;
  final VoidCallback onDelete;
  final VoidCallback onEdit;

  const ReminderCardWidget({
    super.key,
    required this.item,
    required this.onToggle,
    required this.onDelete,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    final repeatLabel = switch (item.repeat) {
      'daily' => l10n.daily,
      'weekly' => l10n.weekly,
      _ => null,
    };

    final categoryLabel = switch (item.category) {
      'MOVIE PREMIERE' => l10n.moviePremiere,
      'TV SHOW' => l10n.tvShowCategory,
      'SHOW PREMIERE' => l10n.showPremiere,
      _ => item.category,
    };

    final subtitleLabel = switch (item.subtitle) {
      'Scheduled Premiere' => l10n.scheduledPremiere,
      'Custom Alert' => l10n.customAlert,
      _ => item.subtitle,
    };

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF131D1B),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFF23322E)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: SizedBox(
              width: 72,
              height: 104,
              child: item.posterUrl.isNotEmpty
                  ? Image.network(
                      item.posterUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) =>
                          _posterPlaceholder(),
                    )
                  : _posterPlaceholder(),
            ),
          ),
          const Gap(12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    CustomText(
                      text: categoryLabel,
                      size: 12,
                      weight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                    Row(
                      children: [
                        InkWell(
                          onTap: onEdit,
                          child: const Icon(
                            Symbols.edit,
                            size: 18,
                            color: AppColors.mutedText,
                          ),
                        ),
                        const Gap(12),
                        InkWell(
                          onTap: () {
                            showDialog(
                              context: context,
                              builder: (dialogContext) => AreYouSureDialog(
                                title: l10n.removeReminderTitle,
                                description: l10n.removeReminderConfirmation(
                                  item.title,
                                ),
                                icon: Symbols.notifications_off,
                                iconColor: AppColors.danger,
                                iconBackgroundColor: AppColors.dangerBackground,
                                confirmText: l10n.remove,
                                cancelText: l10n.cancel,
                                confirmIcon: Symbols.delete,
                                confirmColor: const Color(0xFF990000),
                                onConfirm: () {
                                  Navigator.of(dialogContext).pop();
                                  onDelete();
                                },
                              ),
                            );
                          },
                          child: const Icon(
                            Symbols.delete,
                            size: 18,
                            color: AppColors.mutedText,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const Gap(4),
                CustomText(
                  text: item.title,
                  size: 15,
                  weight: FontWeight.bold,
                  color: Colors.white,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const Gap(2),
                CustomText(
                  text: subtitleLabel,
                  size: 12,
                  weight: FontWeight.w400,
                  color: AppColors.subtleText,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const Gap(10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Symbols.notifications,
                          size: 16,
                          color: AppColors.primary,
                        ),
                        const Gap(4),
                        CustomText(
                          text: item.time,
                          size: 13,
                          weight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                        if (repeatLabel != null) ...[
                          const Gap(8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFF1D2C28),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: CustomText(
                              text: repeatLabel,
                              size: 10,
                              weight: FontWeight.w500,
                              color: AppColors.primary,
                            ),
                          ),
                        ],
                      ],
                    ),
                    Transform.scale(
                      scale: 0.8,
                      child: Switch(
                        value: item.isEnabled,
                        onChanged: onToggle,
                        activeThumbColor: AppColors.darkSurface,
                        activeTrackColor: AppColors.primary,
                        inactiveTrackColor: AppColors.border,
                        inactiveThumbColor: AppColors.subtleText,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _posterPlaceholder() {
    return Container(
      color: const Color(0xFF1B2825),
      child: const Center(
        child: Icon(Symbols.movie, color: AppColors.primary, size: 32),
      ),
    );
  }
}
