
import 'package:movixapp/Widgets/custom_text.dart';
import 'package:movixapp/Widgets/svg_image.dart';
import 'package:flutter/material.dart';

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
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final textColor = theme.colorScheme.onSurface;
    final buttonBackground = theme.colorScheme.surface;
    final outlineColor = borderColor ??
        (isDark
            ? const Color(0xFF26322D)
            : const Color(0xFFD0DED6));

    return OutlinedButton(
      style: OutlinedButton.styleFrom(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
        side: BorderSide(
          color: outlineColor,
          width: 2,
        ),
        minimumSize: const Size(double.infinity, 50),
        elevation: 0,
        backgroundColor: buttonBackground,
      ),
      onPressed: isLoading ? null : onPressed,
      child: isLoading
          ? SizedBox(
              height: 20,
              width: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: theme.colorScheme.primary,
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
                      Positioned(
                        left: 0,
                        child: SvgImage(
                          path: imageUrl!,
                          size: 26,
                        ),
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
