import 'package:flutter/material.dart';
import 'package:movixapp/Widgets/media_poster.dart';
import 'package:movixapp/Widgets/section_title.dart';
import 'package:movixapp/features/details/data/media_details.dart';
import 'package:movixapp/core/constants/app_colors.dart';
import 'package:movixapp/l10n/app_localizations.dart';

/// Watch button for movies and series. Watching is not available yet,
/// Watch button Always grayscale with a WATCHING SOON banner
class WatchSection extends StatelessWidget {
  final MediaDetails details;

  const WatchSection({super.key, required this.details});
  static const _accent = AppColors.primary;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    // Watching is not available yet for any title, so the text is fixed
    final banner = l10n.watchingSoon;
    final title = details.isTv ? l10n.watchSeries : l10n.watchMovie;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionTitle(title: title),
          const SizedBox(height: 12),
          MediaPoster(
            url: details.backdrop ?? details.poster,
            bannerText: banner,
            accentColor: _accent,
            aspectRatio: 16 / 9,
            radius: 18,
          ),
        ],
      ),
    );
  }
}
