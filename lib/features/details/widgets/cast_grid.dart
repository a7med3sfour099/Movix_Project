
import 'package:flutter/material.dart';
import 'package:movixapp/core/constants/app_colors.dart';
import 'package:movixapp/Widgets/person_avatar.dart';
import 'package:movixapp/features/actors/screens/actor_profile_screen.dart';
import 'package:movixapp/features/details/data/cast_member.dart';
import 'package:movixapp/l10n/app_localizations.dart';

/// 3-column grid of the cast. Tap a person to open the actor profile.
class CastGrid extends StatelessWidget {
  final List<CastMember> cast;

  /// TMDB can return hundreds of names; the first ones are the main cast.
  final int maxItems;

  const CastGrid({super.key, required this.cast, this.maxItems = 30});

  @override
  Widget build(BuildContext context) {
    if (cast.isEmpty) {
      final l10n = AppLocalizations.of(context)!;
      final isDark = Theme.of(context).brightness == Brightness.dark;

      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 40),
        child: Center(
          child: Text(
            l10n.castNotAnnouncedYet,
            style: TextStyle(
              color: isDark ? AppColors.tertiary : LightColors.tertiary,
            ),
          ),
        ),
      );
    }

    final scaler = MediaQuery.textScalerOf(context);
    final nameHeight = scaler.scale(15) * 1.2 * 2;
    final subtitleHeight = scaler.scale(12) * 1.2;
    final cardHeight = 92 + 8 + nameHeight + 2 + subtitleHeight + 4;

    final shown = cast.take(maxItems).toList();

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 8,
        mainAxisSpacing: 16,
        mainAxisExtent: cardHeight,
      ),
      itemCount: shown.length,
      itemBuilder: (context, i) {
        final member = shown[i];

        return PersonAvatar(
          name: member.name,
          subtitle: member.character,
          image: member.image,
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ActorProfileScreen(id: member.id),
            ),
          ),
        );
      },
    );
  }
}
