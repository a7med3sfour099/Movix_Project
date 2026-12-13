
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:movixapp/Widgets/custom_elevated_button.dart';
import 'package:movixapp/Widgets/custom_text.dart';
import 'package:movixapp/core/constants/app_colors.dart';
import 'package:movixapp/features/details/cubit/rating.dart';
import 'package:movixapp/l10n/app_localizations.dart';

class RatingDialog extends StatelessWidget {
  final String mediaType;
  final int initialRating;

  const RatingDialog({
    super.key,
    required this.mediaType,
    this.initialRating = 0,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final backgroundColor = isDark
        ? AppColors.background
        : LightColors.background;

    final textColor = isDark
        ? AppColors.secondary
        : LightColors.secondary;

    final closeIconColor = isDark
        ? Colors.white70
        : LightColors.tertiary;

    final primaryColor = Theme.of(context).colorScheme.primary;

    return BlocProvider(
      create: (_) => RatingCubit(initialRating),
      child: BlocBuilder<RatingCubit, int>(
        builder: (context, rating) {
          final cubit = context.read<RatingCubit>();

          return Dialog(
            backgroundColor: backgroundColor,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
              side: BorderSide(
                color: primaryColor.withValues(alpha: 0.3),
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Align(
                    alignment: Alignment.centerRight,
                    child: IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: Icon(
                        Symbols.close,
                        color: closeIconColor,
                      ),
                    ),
                  ),

                  Icon(
                    Symbols.star,
                    color: primaryColor,
                    size: 30,
                    fill: 1,
                  ),

                  const SizedBox(height: 12),

                  CustomText(
                    text: mediaType == 'tv'
                        ? l10n.rateThisTvShow
                        : l10n.rateThisMovie,
                    size: 21,
                    color: textColor,
                    weight: FontWeight.bold,
                    textAlign: TextAlign.center,
                  ),

                  const SizedBox(height: 10),

                  CustomText(
                    text: l10n.howWouldYouRateIt,
                    size: 16,
                    color: textColor,
                    textAlign: TextAlign.center,
                  ),

                  const SizedBox(height: 24),

                  Row(
                    children: List.generate(
                      5,
                      (index) => Expanded(
                        child: IconButton(
                          padding: EdgeInsets.zero,
                          visualDensity: VisualDensity.compact,
                          constraints: const BoxConstraints(
                            minWidth: 0,
                            minHeight: 40,
                          ),
                          onPressed: () => cubit.selectRating(index + 1),
                          icon: Icon(
                            Symbols.star,
                            size: 34,
                            fill: index < rating ? 1 : 0,
                            color: primaryColor,
                          ),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 12),

                  CustomText(
                    text: rating == 0 ? l10n.selectYourRating : '$rating / 5',
                    size: 18,
                    color: primaryColor,
                    weight: FontWeight.bold,
                  ),

                  const SizedBox(height: 24),

                  CustomElevatedbutton(
                    text: l10n.submitRating,
                    onPressed: rating == 0
                        ? null
                        : () => Navigator.pop(context, rating),
                    backgroundColor: primaryColor,
                  ),

                  const SizedBox(height: 8),

                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: CustomText(
                      text: l10n.cancel,
                      size: 14,
                      color: textColor,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
