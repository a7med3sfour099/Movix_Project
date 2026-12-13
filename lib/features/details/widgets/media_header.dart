
import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:movixapp/Widgets/info_chip.dart';
import 'package:movixapp/Widgets/media_poster.dart';
import 'package:movixapp/core/utils/date_utils.dart';
import 'package:movixapp/features/details/data/media_details.dart';
import 'package:movixapp/core/constants/app_colors.dart';
import 'package:movixapp/l10n/app_localizations.dart';

// Shows the title, backdrop, poster, and key details for movies and TV shows
class MediaHeader extends StatelessWidget {
  final MediaDetails details;

  const MediaHeader({super.key, required this.details});

  String _formatRuntime(AppLocalizations l10n) {
    final d = details;

    if (d.isTv) {
      if (d.numberOfSeasons <= 0) return '';

      final seasonLabel = d.numberOfSeasons == 1 ? l10n.season : l10n.seasons;

      return '${d.numberOfSeasons} $seasonLabel';
    }

    if (d.runtimeMinutes <= 0) return '';

    final hours = d.runtimeMinutes ~/ 60;
    final minutes = d.runtimeMinutes % 60;

    if (hours == 0) {
      return '$minutes${l10n.minutes}';
    }

    if (minutes == 0) {
      return '$hours${l10n.hours}';
    }

    return '$hours${l10n.hours} $minutes${l10n.minutes}';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final d = details;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final banner = d.isUnreleased
        ? (d.date.isEmpty ? l10n.stayTuned : l10n.comingSoon)
        : null;

    final greenLine = [
      d.isTv ? l10n.tvShow : l10n.movie,
      if (d.year.isNotEmpty) d.year,
    ].join(' \u2022 ');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 330,
          child: Stack(
            children: [
              _backdrop(d.backdrop, banner, isDark),
              Positioned(
                left: 16,
                right: 16,
                bottom: 0,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    SizedBox(
                      width: 120,
                      child: MediaPoster(
                        url: d.poster,
                        bannerText: banner,
                        radius: 16,
                        compact: true,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: _titleBlock(
                        context,
                        greenLine,
                        l10n,
                        isDark,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              if (d.language.isNotEmpty) InfoChip(text: d.language),
              if (d.isUnreleased) InfoChip(text: l10n.notReleasedYet),
              for (final g in d.genres) InfoChip(text: g, highlight: true),
            ],
          ),
        ),
      ],
    );
  }

  Widget _titleBlock(
    BuildContext context,
    String greenLine,
    AppLocalizations l10n,
    bool isDark,
  ) {
    final runtime = _formatRuntime(l10n);
    final d = details;

    final ratingText = d.voteCount == 0
        ? d.rating
        : '${d.rating} (${compactCount(d.voteCount)})';

    final primaryColor = Theme.of(context).colorScheme.primary;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          greenLine,
          style: TextStyle(
            color: primaryColor,
            fontSize: 14,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.5,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          d.title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: isDark ? Colors.white : LightColors.secondary,
            fontSize: 24,
            fontWeight: FontWeight.w800,
            height: 1.15,
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            InfoChip(
              text: ratingText,
              icon: Symbols.star,
              highlight: true,
              fontSize: 12,
            ),
            if (d.certification.isNotEmpty)
              InfoChip(text: d.certification, fontSize: 12),
            if (runtime.isNotEmpty) InfoChip(text: runtime, fontSize: 12),
          ],
        ),
      ],
    );
  }

  Widget _backdrop(String? url, String? banner, bool isDark) {
    final gradientBottom = isDark
        ? AppColors.darkSurface
        : LightColors.background;

    final gradientTop = isDark
        ? const Color(0x330B1512)
        : const Color(0x33FFFFFF);

    return Stack(
      fit: StackFit.expand,
      children: [
        Positioned(
          left: 0,
          right: 0,
          top: 0,
          height: 230,
          child: MediaPoster(
            url: url,
            bannerText: banner,
            aspectRatio: 16 / 9,
            radius: 0,
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          top: 0,
          height: 230,
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [gradientTop, gradientBottom],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
