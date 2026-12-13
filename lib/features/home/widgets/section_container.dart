
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:movixapp/Widgets/custom_text.dart';
import 'package:movixapp/core/constants/app_colors.dart';
import 'package:movixapp/core/localization/locale_cubit.dart';
import 'package:movixapp/core/network/app_exception_localizer.dart';
import 'package:movixapp/core/network/result.dart';
import 'package:movixapp/features/home/cubit/section_state.dart';
import 'package:movixapp/features/home/widgets/media_card.dart';
import 'package:movixapp/features/home/cubit/section_cubit.dart';
import 'package:movixapp/features/home/data/media_item.dart';
import 'package:movixapp/features/home/widgets/section_skeleton.dart';
import 'package:movixapp/l10n/app_localizations.dart';

class SectionContainer extends StatelessWidget {
  final String title;
  final Future<Result<List<MediaItem>>> Function() fetch;
  final bool upcoming;
  final VoidCallback? onSeeMore;

  const SectionContainer({
    super.key,
    required this.title,
    required this.fetch,
    this.upcoming = false,
    this.onSeeMore,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    final isDark = Theme.of(context).brightness == Brightness.dark;

    final textColor = isDark
        ? AppColors.secondary
        : LightColors.secondary;

    return BlocProvider(
      create: (_) => SectionCubit(fetch)..loadItems(),
      child: BlocListener<LocaleCubit, Locale>(
        listenWhen: (previous, current) =>
            previous.languageCode != current.languageCode,
        listener: (context, locale) {
          context.read<SectionCubit>().loadItems();
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            titleRow(context, l10n),
            const SizedBox(height: 12),
            BlocBuilder<SectionCubit, SectionState>(
              builder: (context, state) {
                return switch (state) {
                  SectionInitial() ||
                  SectionLoading() => const SectionSkeleton(),
                  SectionLoaded(:final items) =>
                    items.isEmpty
                        ? messageBox(
                            Text(
                              l10n.nothingHereYet,
                              style: TextStyle(color: textColor),
                            ),
                          )
                        : itemsList(items),
                  SectionFailure(:final message) => messageBox(
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          AppExceptionLocalizer.getMessage(l10n, message),
                          style: TextStyle(color: textColor),
                        ),
                        TextButton(
                          onPressed: () =>
                              context.read<SectionCubit>().loadItems(),
                          child: Text(l10n.tryAgain),
                        ),
                      ],
                    ),
                  ),
                };
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget titleRow(BuildContext context, AppLocalizations l10n) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final textColor = isDark
        ? AppColors.secondary
        : LightColors.secondary;

    final primaryColor = Theme.of(context).colorScheme.primary;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        CustomText(
          text: title,
          color: textColor,
          size: 18,
          weight: FontWeight.w800,
        ),
        InkWell(
          onTap: onSeeMore,
          child: Text(
            l10n.seeMore,
            style: TextStyle(
              color: primaryColor,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  Widget messageBox(Widget message) {
    return SizedBox(height: 300, child: Center(child: message));
  }

  Widget itemsList(List<MediaItem> items) {
    return SizedBox(
      height: 300,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: items.length,
        separatorBuilder: (context, index) => const SizedBox(width: 12),
        itemBuilder: (context, index) =>
            MediaCard(item: items[index], upcoming: upcoming),
      ),
    );
  }
}
