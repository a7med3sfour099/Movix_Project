
import 'package:flutter/material.dart';
import 'package:movixapp/Widgets/expandable_text.dart';
import 'package:movixapp/Widgets/section_title.dart';
import 'package:movixapp/features/details/data/media_details.dart';
import 'package:movixapp/features/details/widgets/star_rating.dart';
import 'package:movixapp/l10n/app_localizations.dart';

class MediaAboutTab extends StatelessWidget {
  final MediaDetails details;

  const MediaAboutTab({super.key, required this.details});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    final overview = details.overview.isEmpty
        ? l10n.noOverviewAvailable
        : details.overview;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionTitle(title: l10n.overview),
        const SizedBox(height: 12),
        ExpandableText(text: overview),
        const SizedBox(height: 28),
        Row(
          children: [
            Text(
              l10n.averageRating,
              style: TextStyle(
                color: theme.colorScheme.onSurface,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(width: 20),
            StarRating(score: details.rawRating),
          ],
        ),
      ],
    );
  }
}
