import 'package:flutter/material.dart';
import 'package:movixapp/Widgets/custom_elevated_button.dart';
import 'package:movixapp/Widgets/custom_outlined_button.dart';
import 'package:movixapp/Widgets/custom_text.dart';

class AreYouSureDialog extends StatelessWidget {
  const AreYouSureDialog({
    super.key,
    required this.title,
    required this.description,
    required this.icon,
    this.iconColor,
    this.iconBackgroundColor,
    this.confirmText = 'Log out',
    this.confirmIcon = Icons.logout_rounded,
    this.confirmColor,
    this.cancelText = 'Cancel',
    this.onConfirm,
    this.onCancel,
  });

  final String title;
  final String description;
  final IconData icon;
  final Color? iconColor;
  final Color? iconBackgroundColor;
  final String confirmText;
  final IconData? confirmIcon;
  final Color? confirmColor;
  final String cancelText;
  final VoidCallback? onConfirm;
  final VoidCallback? onCancel;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    final resolvedConfirmColor = confirmColor ?? colorScheme.error;
    final resolvedIconColor = iconColor ?? colorScheme.onErrorContainer;
    final resolvedIconBackgroundColor =
        iconBackgroundColor ?? colorScheme.errorContainer;

    return Dialog(
      backgroundColor: colorScheme.surface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 24),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: resolvedIconBackgroundColor,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: resolvedIconColor, size: 24),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: CustomText(
                    text: title,
                    size: 20,
                    weight: FontWeight.w700,
                    color: colorScheme.onSurface,
                    textAlign: TextAlign.start,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            CustomText(
              text: description,
              size: 14,
              weight: FontWeight.w400,
              color: colorScheme.onSurfaceVariant,
              height: 1.4,
              maxLines: 5,
              textAlign: TextAlign.start,
            ),
            const SizedBox(height: 24),
            CustomElevatedbutton(
              text: confirmText,
              backgroundColor: resolvedConfirmColor,
              onPressed: onConfirm,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (confirmIcon != null) ...[
                    Icon(confirmIcon, size: 18, color: Colors.white),
                    const SizedBox(width: 8),
                  ],
                  CustomText(
                    text: confirmText,
                    size: 16,
                    color: Colors.white,
                    weight: FontWeight.w600,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            CustomOutlinedButton(
              text: cancelText,
              borderColor: colorScheme.outline,
              onPressed: onCancel ?? () => Navigator.of(context).pop(),
              child: Center(
                child: CustomText(
                  text: cancelText,
                  size: 16,
                  color: colorScheme.onSurface,
                  weight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
