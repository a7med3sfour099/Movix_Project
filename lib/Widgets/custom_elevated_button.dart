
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
    final isDark = theme.brightness == Brightness.dark;

    final buttonColor = backgroundColor ?? theme.colorScheme.primary;
    final foregroundColor = isDark ? const Color(0xFF0C1514) : Colors.white;

    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
        backgroundColor: buttonColor,
        disabledBackgroundColor: buttonColor,
        foregroundColor: foregroundColor,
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
