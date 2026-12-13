import 'package:flutter/material.dart';
import 'package:movixapp/Widgets/expandable_text.dart';
import 'package:movixapp/Widgets/section_title.dart';
import 'package:movixapp/features/actors/data/person_details.dart';
import 'package:movixapp/features/actors/widgets/aliases_card.dart';
import 'package:movixapp/features/actors/widgets/photo_gallery.dart';
import 'package:movixapp/l10n/app_localizations.dart';

class ActorAboutTab extends StatelessWidget {
  final PersonDetails person;

  const ActorAboutTab({super.key, required this.person});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final bio = person.biography.isEmpty
        ? l10n.noBiographyAvailable
        : person.biography;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AliasesCard(aliases: person.aliases),
        if (person.aliases.isNotEmpty) const SizedBox(height: 24),
        SectionTitle(title: l10n.biography),
        const SizedBox(height: 12),
        ExpandableText(text: bio),
        const SizedBox(height: 28),
        PhotoGallery(title: person.name, photos: person.photos),
      ],
    );
  }
}
