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
                color: const Color(0xFF13221C),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFF23352E)),
              ),
              child: Row(
                children: [
                  const Icon(
                    Symbols.search,
                    color: AppColors.subtleText,
                    size: 20,
                  ),
                  const Gap(10),
                  Expanded(
                    child: TextField(
                      controller: cubit.searchController,
                      onChanged: cubit.onSearchChanged,
                      onSubmitted: cubit.search,
                      textInputAction: TextInputAction.search,
                      style: const TextStyle(color: Colors.white, fontSize: 14),
                      decoration: InputDecoration(
                        hintText: state.type == SearchType.movies
                            ? l10n.searchMovies
                            : l10n.searchTvShows,
                        hintStyle: const TextStyle(
                          color: Color(0xFF5C6C66),
                          fontSize: 14,
                        ),
                        border: InputBorder.none,
                      ),
                    ),
                  ),
                  if (state.isSearching)
                    const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.primary,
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
                  color: const Color(0xFF13221C),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFF23352E)),
                ),
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: state.searchResults.length,
                  separatorBuilder: (context, index) =>
                      const Divider(color: AppColors.border, height: 1),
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
                                        color: const Color(0xFF1B2825),
                                        child: const Icon(
                                          Symbols.movie,
                                          size: 18,
                                          color: AppColors.primary,
                                        ),
                                      ),
                                )
                              : Container(
                                  width: 32,
                                  height: 48,
                                  color: const Color(0xFF1B2825),
                                  child: const Icon(
                                    Symbols.movie,
                                    size: 18,
                                    color: AppColors.primary,
                                  ),
                                ),
                        ),
                        title: Text(
                          item.title,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        subtitle: Text(
                          item.year != null ? '${item.year}' : item.type,
                          style: const TextStyle(
                            color: AppColors.subtleText,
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
