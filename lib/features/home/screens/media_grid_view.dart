import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:movixapp/core/network/app_exception_localizer.dart';
import 'package:movixapp/core/network/app_exceptions.dart';
import 'package:movixapp/features/home/cubit/media_grid_cubit.dart';
import 'package:movixapp/features/home/cubit/media_grid_state.dart';
import 'package:movixapp/features/home/data/media_item.dart';
import 'package:movixapp/features/home/widgets/media_card.dart';
import 'package:movixapp/features/home/widgets/media_grid_skeleton.dart';
import 'package:movixapp/l10n/app_localizations.dart';

/// Two-column grid of media cards. Needs a [MediaGridCubit] above it.
class MediaGridView extends StatelessWidget {
  final String? emptyMessage;
  final bool upcoming;

  const MediaGridView({super.key, this.emptyMessage, this.upcoming = false});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colorScheme = Theme.of(context).colorScheme;

    return BlocBuilder<MediaGridCubit, MediaGridState>(
      builder: (context, state) {
        return switch (state) {
          MediaGridInitial() || MediaGridLoading() => const MediaGridSkeleton(),
          MediaGridFailure(:final message) => Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  AppExceptionLocalizer.getMessage(l10n, message),
                  style: TextStyle(color: colorScheme.onSurface),
                ),
                TextButton(
                  onPressed: () => context.read<MediaGridCubit>().load(),
                  child: Text(l10n.tryAgain),
                ),
              ],
            ),
          ),
          final MediaGridLoaded loaded => _buildLoaded(context, loaded, l10n),
        };
      },
    );
  }

  Widget _buildLoaded(
    BuildContext context,
    MediaGridLoaded state,
    AppLocalizations l10n,
  ) {
    final items = state.visible;

    if (state.searching) {
      return const MediaGridSkeleton();
    }

    if (items.isEmpty) {
      return _buildEmpty(context, state, l10n);
    }

    return _buildGrid(context, items, state, l10n);
  }

  Widget _buildEmpty(
    BuildContext context,
    MediaGridLoaded state,
    AppLocalizations l10n,
  ) {
    final colorScheme = Theme.of(context).colorScheme;

    if (state.loadMoreError != null) {
      return _buildRetry(context, state.loadMoreError!, l10n);
    }

    if (state.loadingMore || (state.query.isNotEmpty && state.hasMore)) {
      return const MediaGridSkeleton();
    }

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            state.query.isNotEmpty
                ? l10n.noResultsFor(state.query)
                : emptyMessage ?? l10n.nothingHereYet,
            textAlign: TextAlign.center,
            style: TextStyle(color: colorScheme.onSurfaceVariant),
          ),
          if (state.hasMore) ...[
            const SizedBox(height: 12),
            TextButton(
              onPressed: () => context.read<MediaGridCubit>().loadMore(),
              child: Text(l10n.loadMore),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildRetry(
    BuildContext context,
    AppException message,
    AppLocalizations l10n,
  ) {
    final colorScheme = Theme.of(context).colorScheme;

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            AppExceptionLocalizer.getMessage(l10n, message),
            textAlign: TextAlign.center,
            style: TextStyle(color: colorScheme.onSurfaceVariant),
          ),
          TextButton(
            onPressed: () => context.read<MediaGridCubit>().loadMore(),
            child: Text(l10n.retry),
          ),
        ],
      ),
    );
  }

  Widget _buildGrid(
    BuildContext context,
    List<MediaItem> items,
    MediaGridLoaded state,
    AppLocalizations l10n,
  ) {
    final colorScheme = Theme.of(context).colorScheme;

    return LayoutBuilder(
      builder: (context, constraints) {
        const horizontalPadding = 16.0;
        const spacing = 12.0;

        final cellWidth =
            (constraints.maxWidth - horizontalPadding * 2 - spacing) / 2;

        return Stack(
          children: [
            NotificationListener<ScrollNotification>(
              onNotification: (notification) {
                if (notification.metrics.extentAfter < 500) {
                  context.read<MediaGridCubit>().loadMore();
                }
                return false;
              },
              child: GridView.builder(
                padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 16, 24),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: spacing,
                  mainAxisSpacing: 16,
                  mainAxisExtent: cellWidth * 1.5 + 56,
                ),
                itemCount: items.length,
                itemBuilder: (context, index) => MediaCard(
                  item: items[index],
                  upcoming: upcoming,
                  width: double.infinity,
                ),
              ),
            ),

            if (state.loadingMore)
              Positioned(
                left: 0,
                right: 0,
                bottom: 8,
                child: Center(
                  child: SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: colorScheme.primary,
                    ),
                  ),
                ),
              ),

            if (state.loadMoreError != null)
              Positioned(
                left: 0,
                right: 0,
                bottom: 8,
                child: Center(
                  child: Material(
                    color: colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(12),
                    elevation: 4,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Flexible(
                            child: Text(
                              AppExceptionLocalizer.getMessage(
                                l10n,
                                state.loadMoreError!,
                              ),
                              style: TextStyle(color: colorScheme.onSurface),
                            ),
                          ),
                          TextButton(
                            onPressed: () =>
                                context.read<MediaGridCubit>().loadMore(),
                            child: Text(l10n.retry),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
