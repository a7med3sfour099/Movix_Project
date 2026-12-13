import 'package:flutter/material.dart';
import 'package:movixapp/Widgets/custom_text.dart';

class CustomElevatedbutton extends StatelessWidget {
  const CustomElevatedbutton({
    super.key,
    required this.text,
    this.onPressed,
    this.child,
    this.backgroundColor,
    this.size = 20,
    this.isLoading = false,
  });

  final String text;
  final VoidCallback? onPressed;
  final Widget? child;
  final Color? backgroundColor;
  final double size;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final buttonColor = backgroundColor ?? colorScheme.primary;
    final foregroundColor = colorScheme.onPrimary;

    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        backgroundColor: buttonColor,
        foregroundColor: foregroundColor,
        disabledBackgroundColor: buttonColor.withValues(alpha: 0.5),
        disabledForegroundColor: foregroundColor.withValues(alpha: 0.7),
        minimumSize: const Size(double.infinity, 50),
      ),
      onPressed: isLoading ? null : onPressed,
      child: isLoading
          ? SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(
                strokeWidth: 2.5,
                color: foregroundColor,
              ),
            )
          : child ??
                CustomText(
                  text: text,
                  size: size,
                  color: foregroundColor,
                  weight: FontWeight.bold,
                  textAlign: TextAlign.center,
                ),
    );
  }
}
