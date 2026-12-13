
import 'package:flutter/material.dart';
import 'package:movixapp/Widgets/custom_text.dart';
import 'package:movixapp/core/constants/app_colors.dart';

class CustomAppbar extends StatelessWidget implements PreferredSizeWidget {
  const CustomAppbar({
    super.key,
    required this.title,
    this.back,
    this.onPressed,
  });

  final String title;
  final bool? back;
  final VoidCallback? onPressed;

  @override
  Size get preferredSize => const Size.fromHeight(60);

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AppBar(
      elevation: 0,
      scrolledUnderElevation: 0,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      surfaceTintColor: Colors.transparent,
      automaticallyImplyLeading: false,
      leading: back == true
          ? Padding(
              padding: const EdgeInsets.all(10.0),
              child: CircleAvatar(
                radius: 18,
                backgroundColor: isDark
                    ? const Color(0xFF182120)
                    : LightColors.inputFieldBackground,
                child: IconButton(
                  padding: EdgeInsets.zero,
                  iconSize: 20,
                  icon: Icon(
                    Icons.arrow_back,
                    color: isDark
                        ? AppColors.secondary
                        : LightColors.secondary,
                  ),
                  onPressed: onPressed ??
                      () {
                        Navigator.pop(context);
                      },
                ),
              ),
            )
          : null,
      title: CustomText(
        text: title,
        size: 20,
        weight: FontWeight.bold,
        color: isDark ? Colors.white : LightColors.secondary,
      ),
      centerTitle: true,
    );
  }
}
