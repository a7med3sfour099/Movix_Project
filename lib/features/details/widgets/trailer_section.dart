
import 'package:flutter/material.dart';
import 'package:movixapp/Widgets/section_title.dart';
import 'package:movixapp/features/details/widgets/trailer_player.dart';
import 'package:movixapp/core/constants/app_colors.dart';
import 'package:movixapp/l10n/app_localizations.dart';

/// "Official Trailer" title + player.
/// Shows a small message when TMDB has no trailer for this title.
class TrailerSection extends StatelessWidget {
  final String? videoKey;

  const TrailerSection({super.key, required this.videoKey});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final key = videoKey;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final backgroundColor = isDark
        ? AppColors.quaternary
        : LightColors.inputSurface;
    final borderColor = isDark ? AppColors.border : LightColors.border;
    final textColor = isDark ? AppColors.tertiary : LightColors.tertiary;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionTitle(title: l10n.officialTrailer),
          const SizedBox(height: 12),
          if (key != null)
            TrailerPlayer(key: ValueKey(key), videoKey: key)
          else
            AspectRatio(
              aspectRatio: 16 / 9,
              child: Container(
                decoration: BoxDecoration(
                  color: backgroundColor,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: borderColor),
                ),
                child: Center(
                  child: Text(
                    l10n.trailerNotAvailable,
                    style: TextStyle(color: textColor),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
