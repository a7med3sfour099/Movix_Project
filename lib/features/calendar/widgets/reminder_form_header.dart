import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:movixapp/Widgets/custom_text.dart';
import 'package:movixapp/core/constants/app_colors.dart';

class ReminderFormHeader extends StatelessWidget {
  final bool isEditing;

  const ReminderFormHeader({super.key, required this.isEditing});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CustomText(
              text: isEditing ? 'Edit Reminder' : 'App Reminder',
              size: 22,
              weight: FontWeight.bold,
              color: Colors.white,
            ),
            const Gap(4),
            const CustomText(
              text: 'Schedule alerts for upcoming premiers',
              size: 13,
              color: AppColors.subtleText,
            ),
          ],
        ),
        InkWell(
          onTap: () => Navigator.of(context).pop(),
          borderRadius: BorderRadius.circular(20),
          child: Container(
            padding: const EdgeInsets.all(8),
            decoration: const BoxDecoration(
              color: Color(0xFF1B2A25),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Symbols.close,
              color: AppColors.mutedText,
              size: 20,
            ),
          ),
        ),
      ],
    );
  }
}
