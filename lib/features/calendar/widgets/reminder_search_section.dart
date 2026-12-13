
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:movixapp/core/constants/app_colors.dart';
import 'package:movixapp/features/calendar/cubit/add_reminder_cubit.dart';
import 'package:movixapp/features/calendar/cubit/add_reminder_state.dart';
import 'package:movixapp/features/calendar/widgets/selected_media_card.dart';
import 'package:movixapp/features/search/data/search_filters.dart';
import 'package:movixapp/l10n/app_localizations.dart';

class ReminderSearchSection extends StatelessWidget {
  const ReminderSearchSection({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<AddReminderCubit>();
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final surfaceColor = isDark
        ? AppColors.inputSurface
        : LightColors.inputFieldBackground;

    final borderColor = isDark
        ? AppColors.border
        : LightColors.border;

    final secondaryTextColor = isDark
        ? AppColors.subtleText
        : LightColors.subtleText;

    final placeholderColor = isDark
        ? AppColors.cardSurface
        : LightColors.inputSurface;

    final textColor = theme.colorScheme.onSurface;
    final primaryColor = theme.colorScheme.primary;

    return BlocBuilder<AddReminderCubit, AddReminderState>(
      buildWhen: (previous, current) =>
          previous.type != current.type ||
          previous.isSearching != current.isSearching ||
          previous.searchResults != current.searchResults ||
          previous.selectedMedia != current.selectedMedia,
      builder: (context, state) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                color: surfaceColor,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: borderColor),
              ),
              child: Row(
                children: [
                  Icon(
                    Symbols.search,
                    color: secondaryTextColor,
                    size: 20,
                  ),
                  const Gap(10),
                  Expanded(
                    child: TextField(
                      controller: cubit.searchController,
                      onChanged: cubit.onSearchChanged,
                      onSubmitted: cubit.search,
                      textInputAction: TextInputAction.search,
                      style: TextStyle(
                        color: textColor,
                        fontSize: 14,
                      ),
                      decoration: InputDecoration(
                        hintText: state.type == SearchType.movies
                            ? l10n.searchMovies
                            : l10n.searchTvShows,
                        hintStyle: TextStyle(
                          color: secondaryTextColor,
                          fontSize: 14,
                        ),
                        border: InputBorder.none,
                      ),
                    ),
                  ),
                  if (state.isSearching)
                    SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: primaryColor,
                      ),
                    ),
                ],
              ),
            ),
            const Gap(10),
            if (state.selectedMedia != null)
              SelectedMediaCard(media: state.selectedMedia!)
            else if (state.searchResults.isNotEmpty)
              Container(
                constraints: const BoxConstraints(maxHeight: 180),
                decoration: BoxDecoration(
                  color: surfaceColor,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: borderColor),
                ),
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: state.searchResults.length,
                  separatorBuilder: (context, index) => Divider(
                    color: borderColor,
                    height: 1,
                  ),
                  itemBuilder: (context, index) {
                    final item = state.searchResults[index];

                    return Material(
                      color: Colors.transparent,
                      child: ListTile(
                        dense: true,
                        leading: ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: item.image != null
                              ? Image.network(
                                  item.image!,
                                  width: 32,
                                  height: 48,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) =>
                                      Container(
                                        width: 32,
                                        height: 48,
                                        color: placeholderColor,
                                        child: Icon(
                                          Symbols.movie,
                                          size: 18,
                                          color: primaryColor,
                                        ),
                                      ),
                                )
                              : Container(
                                  width: 32,
                                  height: 48,
                                  color: placeholderColor,
                                  child: Icon(
                                    Symbols.movie,
                                    size: 18,
                                    color: primaryColor,
                                  ),
                                ),
                        ),
                        title: Text(
                          item.title,
                          style: TextStyle(
                            color: textColor,
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        subtitle: Text(
                          item.year != null ? '${item.year}' : item.type,
                          style: TextStyle(
                            color: secondaryTextColor,
                            fontSize: 11,
                          ),
                        ),
                        onTap: () => cubit.selectMedia(item),
                      ),
                    );
                  },
                ),
              ),
          ],
        );
      },
    );
  }
}
