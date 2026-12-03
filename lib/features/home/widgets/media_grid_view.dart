import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:movixapp/core/constants/app_colors.dart';
import 'package:movixapp/features/home/cubit/media_grid_cubit.dart';
import 'package:movixapp/features/home/cubit/media_grid_state.dart';
import 'package:movixapp/features/home/data/media_item.dart';
import 'package:movixapp/features/home/widgets/media_card.dart';
import 'package:movixapp/features/home/widgets/media_grid_skeleton.dart';

/// Two-column grid of media cards. Needs a [MediaGridCubit] above it.
class MediaGridView extends StatelessWidget {
  final String emptyMessage;
  final bool upcoming;

  const MediaGridView({
    super.key,
    this.emptyMessage = 'Nothing here yet',
    this.upcoming = false,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MediaGridCubit, MediaGridState>(
      builder: (context, state) {
        return switch (state) {
          MediaGridInitial() || MediaGridLoading() => const MediaGridSkeleton(),
          MediaGridFailure(:final message) => Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(message, style: const TextStyle(color: Colors.white)),
                TextButton(
                  onPressed: () => context.read<MediaGridCubit>().load(),
                  child: const Text('Try again'),
                ),
              ],
            ),
          ),
          final MediaGridLoaded loaded => _buildLoaded(context, loaded),
        };
      },
    );
  }

  Widget _buildLoaded(BuildContext context, MediaGridLoaded state) {
    final items = state.visible;

    if (state.searching) {
      return const MediaGridSkeleton();
    }

    if (items.isEmpty) {
      return _buildEmpty(context, state);
    }

    return _buildGrid(context, items, state);
  }

  Widget _buildEmpty(BuildContext context, MediaGridLoaded state) {
    if (state.loadMoreError != null) {
      return _buildRetry(context, state.loadMoreError!);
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
                ? 'No results for "${state.query}"'
                : emptyMessage,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.tertiary),
          ),
          if (state.hasMore) ...[
            const SizedBox(height: 12),
            TextButton(
              onPressed: () => context.read<MediaGridCubit>().loadMore(),
              child: const Text('Load more'),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildRetry(BuildContext context, String message) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.tertiary),
          ),
          TextButton(
            onPressed: () => context.read<MediaGridCubit>().loadMore(),
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  Widget _buildGrid(
    BuildContext context,
    List<MediaItem> items,
    MediaGridLoaded state,
  ) {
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
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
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
              const Positioned(
                left: 0,
                right: 0,
                bottom: 8,
                child: Center(
                  child: SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.primary,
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
                    color: Colors.black87,
                    borderRadius: BorderRadius.circular(12),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Flexible(
                            child: Text(
                              'Failed to load more items',
                              style: TextStyle(color: Colors.white),
                            ),
                          ),
                          TextButton(
                            onPressed: () =>
                                context.read<MediaGridCubit>().loadMore(),
                            child: const Text('Retry'),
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
