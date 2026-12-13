import 'package:movixapp/core/network/app_exception_localizer.dart';
import 'package:movixapp/core/rating_calc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:movixapp/features/search/data/search_api.dart';
import 'package:movixapp/features/search/data/search_filters.dart';
import 'package:movixapp/features/search/cubit/search_sheet_cubit.dart';
import 'package:movixapp/features/search/cubit/search_sheet_state.dart';
import 'package:movixapp/core/constants/app_colors.dart';
import 'package:movixapp/l10n/app_localizations.dart';

const _sheetColor = AppColors.quaternary;
const _chipColor = Color(0xFF1B2823);
const _mutedColor = AppColors.disabledText;

const _sheetShape = RoundedRectangleBorder(
  borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
);

Future<SearchFilters?> showFilterSheet(
  BuildContext context, {
  required SearchFilters current,
  required SearchApiDataSource api,
}) {
  return showModalBottomSheet<SearchFilters>(
    context: context,
    isScrollControlled: true,
    backgroundColor: _sheetColor,
    shape: _sheetShape,
    builder: (_) => BlocProvider(
      create: (_) =>
          SearchFilterSheetCubit(initial: current, api: api)..loadGenres(),
      child: const _FilterSheet(),
    ),
  );
}

class SortChoice {
  final SearchSort sort;
  final bool ascending;

  const SortChoice(this.sort, this.ascending);
}

Future<SortChoice?> showSortSheet(
  BuildContext context, {
  required SearchSort sort,
  required bool ascending,
}) {
  return showModalBottomSheet<SortChoice>(
    context: context,
    backgroundColor: _sheetColor,
    shape: _sheetShape,
    builder: (_) => BlocProvider(
      create: (_) => SearchSortSheetCubit(sort: sort, ascending: ascending),
      child: const _SortSheet(),
    ),
  );
}

// ---------------------------------------------------------------- shared bits

class _SheetHeader extends StatelessWidget {
  final IconData icon;
  final String title;
  final List<Widget> actions;

  const _SheetHeader({
    required this.icon,
    required this.title,
    this.actions = const [],
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: AppColors.primary, size: 22),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        ...actions,
        const SizedBox(width: 8),
        InkWell(
          onTap: () => Navigator.pop(context),
          customBorder: const CircleBorder(),
          child: Container(
            width: 32,
            height: 32,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: _chipColor,
            ),
            child: const Icon(Icons.close, color: Colors.white, size: 18),
          ),
        ),
      ],
    );
  }
}

class _ApplyButton extends StatelessWidget {
  final VoidCallback onPressed;

  const _ApplyButton({required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: ElevatedButton.icon(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.darkSurface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        icon: const Icon(Icons.check, size: 20),
        label: Text(
          AppLocalizations.of(context)!.apply,
          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
        ),
      ),
    );
  }
}

Widget _sectionTitle(String text, {String? trailing}) {
  return Row(
    children: [
      Expanded(
        child: Text(
          text,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 15,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      if (trailing != null)
        Text(
          trailing,
          style: const TextStyle(
            color: AppColors.primary,
            fontSize: 13,
            fontWeight: FontWeight.w700,
          ),
        ),
    ],
  );
}

class _Pill extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final bool showCheck;

  const _Pill({
    required this.label,
    required this.selected,
    required this.onTap,
    this.showCheck = false,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : _chipColor,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (selected && showCheck) ...[
              const Icon(Icons.check, size: 14, color: AppColors.darkSurface),
              const SizedBox(width: 4),
            ],
            Text(
              label,
              style: TextStyle(
                color: selected ? AppColors.darkSurface : Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// --------------------------------------------------------------- filter sheet

class _FilterSheet extends StatelessWidget {
  const _FilterSheet();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final state = context.watch<SearchFilterSheetCubit>().state;
    final draft = state.draft;
    final maxHeight = MediaQuery.of(context).size.height * 0.88;

    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxHeight),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _SheetHeader(
                icon: Symbols.tune,
                title: l10n.filters,
                actions: [
                  TextButton(
                    onPressed: context.read<SearchFilterSheetCubit>().reset,
                    child: Text(
                      l10n.reset,
                      style: TextStyle(color: _mutedColor),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Flexible(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _typeSelector(context, draft, l10n),
                      const SizedBox(height: 20),
                      _sectionTitle(l10n.genres),
                      const SizedBox(height: 10),
                      _genreChips(context, state),
                      const SizedBox(height: 20),
                      _ratingSlider(context, draft),
                      const SizedBox(height: 20),
                      _sectionTitle(l10n.releaseYear),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final decade in searchDecades)
                            _Pill(
                              label: decadeLabel(decade, l10n),
                              selected: draft.decade == decade,
                              onTap: () => context
                                  .read<SearchFilterSheetCubit>()
                                  .setDecade(decade),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              _ApplyButton(onPressed: () => Navigator.pop(context, draft)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _typeSelector(
    BuildContext context,
    SearchFilters draft,
    AppLocalizations l10n,
  ) {
    final typeLabels = {
      SearchType.all: l10n.all,
      SearchType.movies: l10n.movies,
      SearchType.tv: l10n.tvShows,
    };

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: _chipColor,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          for (final entry in typeLabels.entries)
            Expanded(
              child: GestureDetector(
                onTap: () =>
                    context.read<SearchFilterSheetCubit>().setType(entry.key),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  decoration: BoxDecoration(
                    color: draft.type == entry.key
                        ? AppColors.primary
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (draft.type == entry.key) ...[
                        const Icon(
                          Icons.check,
                          size: 14,
                          color: AppColors.darkSurface,
                        ),
                        const SizedBox(width: 4),
                      ],
                      Text(
                        entry.value,
                        style: TextStyle(
                          color: draft.type == entry.key
                              ? AppColors.darkSurface
                              : _mutedColor,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _genreChips(BuildContext context, SearchFilterSheetState state) {
    final l10n = AppLocalizations.of(context)!;
    if (state.loadingGenres) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 12),
        child: Center(
          child: SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: AppColors.primary,
            ),
          ),
        ),
      );
    }
    if (state.genreError != null) {
      return Text(
        AppExceptionLocalizer.getMessage(l10n, state.genreError!),
        style: const TextStyle(color: _mutedColor, fontSize: 13),
      );
    }
    if (state.genres.isEmpty) {
      return Text(
        l10n.noGenresAvailable,
        style: TextStyle(color: _mutedColor, fontSize: 13),
      );
    }
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final name in state.genres)
          _Pill(
            label: name,
            selected: state.draft.genres.contains(name),
            showCheck: true,
            onTap: () =>
                context.read<SearchFilterSheetCubit>().toggleGenre(name),
          ),
      ],
    );
  }

  Widget _ratingSlider(BuildContext context, SearchFilters draft) {
    final l10n = AppLocalizations.of(context)!;
    final value = draft.minRating;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle(
          l10n.filterRating,
          trailing: value == 0
              ? l10n.any
              : '${toFiveScale(value).toStringAsFixed(1)}+',
        ),
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            activeTrackColor: AppColors.primary,
            inactiveTrackColor: _chipColor,
            thumbColor: AppColors.primary,
            overlayColor: AppColors.primary.withValues(alpha: 0.15),
            trackHeight: 4,
          ),
          child: Slider(
            // The slider shows 0 to 5, the filter keeps TMDB's 0 to 10.
            value: toFiveScale(value),
            min: 0,
            max: 5,
            divisions: 10,
            onChanged: (v) =>
                context.read<SearchFilterSheetCubit>().setMinRating(v * 2),
          ),
        ),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('0', style: TextStyle(color: _mutedColor, fontSize: 11)),
              Text('1', style: TextStyle(color: _mutedColor, fontSize: 11)),
              Text('2', style: TextStyle(color: _mutedColor, fontSize: 11)),
              Text('3', style: TextStyle(color: _mutedColor, fontSize: 11)),
              Text('4', style: TextStyle(color: _mutedColor, fontSize: 11)),
              Text('5', style: TextStyle(color: _mutedColor, fontSize: 11)),
            ],
          ),
        ),
      ],
    );
  }
}

// ----------------------------------------------------------------- sort sheet

class _SortSheet extends StatelessWidget {
  const _SortSheet();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final state = context.watch<SearchSortSheetCubit>().state;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _SheetHeader(
              icon: Symbols.swap_vert,
              title: l10n.sortBy,
              actions: [
                InkWell(
                  onTap: context.read<SearchSortSheetCubit>().toggleDirection,
                  customBorder: const CircleBorder(),
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: _chipColor,
                    ),
                    child: Icon(
                      state.ascending
                          ? Icons.arrow_upward
                          : Icons.arrow_downward,
                      color: AppColors.primary,
                      size: 18,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            for (final option in SearchSort.values)
              _option(context, state, option),
            const SizedBox(height: 12),
            _ApplyButton(
              onPressed: () => Navigator.pop(
                context,
                SortChoice(state.sort, state.ascending),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _option(
    BuildContext context,
    SearchSortSheetState state,
    SearchSort option,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final selected = state.sort == option;
    return InkWell(
      onTap: () => context.read<SearchSortSheetCubit>().selectSort(option),
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            Icon(
              selected
                  ? Symbols.radio_button_checked
                  : Symbols.radio_button_unchecked,
              color: selected ? AppColors.primary : _mutedColor,
              size: 22,
            ),
            const SizedBox(width: 12),
            Text(
              option.label(l10n),
              style: TextStyle(
                color: selected ? Colors.white : _mutedColor,
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              '(${option.hint(l10n, state.ascending)})',
              style: const TextStyle(color: _mutedColor, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}
