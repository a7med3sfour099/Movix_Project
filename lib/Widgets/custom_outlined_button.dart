import 'package:flutter/material.dart';
import 'package:movixapp/Widgets/custom_text.dart';
import 'package:movixapp/Widgets/svg_image.dart';

class CustomOutlinedButton extends StatelessWidget {
  const CustomOutlinedButton({
    super.key,
    required this.text,
    this.onPressed,
    this.showIcon = true,
    this.child,
    this.imageUrl,
    this.borderColor,
    this.isLoading = false,
  });

  final String? imageUrl;
  final String text;
  final VoidCallback? onPressed;
  final bool? showIcon;
  final Widget? child;
  final Color? borderColor;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    final textColor = colorScheme.onSurface;
    final buttonBackground = colorScheme.surface;
    final outlineColor = borderColor ?? colorScheme.outline;

    return OutlinedButton(
      style: OutlinedButton.styleFrom(
        foregroundColor: textColor,
        backgroundColor: buttonBackground,
        disabledForegroundColor: textColor.withValues(alpha: 0.5),
        side: BorderSide(color: outlineColor, width: 1.5),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        minimumSize: const Size(double.infinity, 50),
      ),
      onPressed: isLoading ? null : onPressed,
      child: isLoading
          ? SizedBox(
              height: 20,
              width: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: colorScheme.primary,
              ),
            )
          : child ??
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      if (imageUrl != null && showIcon == true)
                        PositionedDirectional(
                          start: 0,
                          child: SvgImage(path: imageUrl!, size: 26),
                        ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 32),
                        child: Center(
                          child: CustomText(
                            text: text,
                            size: 20,
                            color: textColor,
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
