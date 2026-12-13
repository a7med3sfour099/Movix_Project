import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'package:movixapp/core/bottom_bar_cubit.dart';
import 'package:movixapp/core/network/internet_cubit.dart';
import 'package:movixapp/features/library/data/library_filter.dart';
import 'package:movixapp/features/library/views/library_view.dart';
import 'package:movixapp/features/profile/views/profile_screen.dart';
import 'package:movixapp/features/search/data/search_filters.dart';
import 'package:movixapp/features/search/screens/search_screen.dart';
import 'package:movixapp/l10n/app_localizations.dart';

class BottomBar extends StatelessWidget {
  const BottomBar({super.key});

  static const icons = [
    Symbols.movie,
    Symbols.search,
    Symbols.video_library,
    Symbols.person,
  ];

  static Route<void> _routeFor(
    int index,
    SearchType searchType,
    LibraryTab? libraryTab,
    MediaFilter libraryFilter,
  ) {
    switch (index) {
      case 1:
        return MaterialPageRoute<void>(builder: (_) => const SearchScreen());

      case 2:
        return MaterialPageRoute<void>(
          builder: (_) =>
              LibraryView(initialTab: libraryTab, initialFilter: libraryFilter),
        );

      default:
        return MaterialPageRoute<void>(builder: (_) => const ProfileScreen());
    }
  }

  static void open(
    BuildContext context,
    int index, {
    SearchType searchType = SearchType.all,
    LibraryTab? libraryTab,
    MediaFilter libraryFilter = MediaFilter.all,
    bool allowOffline = false,
  }) {
    final isOffline = !context.read<InternetCubit>().state.isConnected;

    if (isOffline && !allowOffline) return;

    final isGuest = FirebaseAuth.instance.currentUser?.isAnonymous ?? false;

    if (isGuest && (index == 2 || index == 3)) {
      Navigator.pushNamed(context, '/guest-mode-error');
      return;
    }

    final cubit = context.read<BottomBarCubit>();
    final navigator = Navigator.of(context);

    if (index != 0 && cubit.state == index) return;

    cubit.selectItem(index);

    if (index == 0) {
      navigator.popUntil((route) => route.isFirst);
      return;
    }

    navigator
        .pushAndRemoveUntil(
          _routeFor(index, searchType, libraryTab, libraryFilter),
          (route) => route.isFirst,
        )
        .then((_) {
          if (cubit.state == index) {
            cubit.selectItem(0);
          }
        });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final isRTL = Directionality.of(context) == TextDirection.rtl;

    final l10n = AppLocalizations.of(context)!;

    final names = [l10n.discover, l10n.search, l10n.library, l10n.profile];

    return BlocBuilder<InternetCubit, InternetState>(
      builder: (context, internetState) {
        final isOffline = !internetState.isConnected;

        return BlocBuilder<BottomBarCubit, int>(
          builder: (context, selected) {
            final cubit = context.read<BottomBarCubit>();

            final safeSelected = selected.clamp(0, icons.length - 1);

            final previousIndex = cubit.previousIndex.clamp(
              0,
              icons.length - 1,
            );

            final distance = (safeSelected - previousIndex).abs();

            // Duration increases with distance to keep sliding speed consistent.
            final animationDuration = Duration(
              milliseconds: 180 * distance.clamp(1, 3),
            );

            return SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 6),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(26),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
                    child: Container(
                      decoration: BoxDecoration(
                        color: colors.surface.withValues(
                          alpha: isDark ? 0.76 : 0.82,
                        ),
                        borderRadius: BorderRadius.circular(26),
                        border: Border.all(
                          color: colors.outlineVariant.withValues(
                            alpha: isDark ? 0.35 : 0.65,
                          ),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(
                              alpha: isDark ? 0.22 : 0.07,
                            ),
                            blurRadius: 24,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: SizedBox(
                        height: 66,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            Positioned.fill(
                              child: TweenAnimationBuilder<double>(
                                tween: Tween<double>(
                                  begin: previousIndex.toDouble(),
                                  end: safeSelected.toDouble(),
                                ),
                                duration: animationDuration,
                                curve: Curves.linear,
                                builder: (context, value, child) {
                                  final alignment = isRTL
                                      ? 1 - (value * 2 / 3)
                                      : -1 + (value * 2 / 3);

                                  return Align(
                                    alignment: Alignment(alignment, 0),
                                    child: FractionallySizedBox(
                                      widthFactor: 0.25,
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 5,
                                        ),
                                        child: child,
                                      ),
                                    ),
                                  );
                                },
                                child: Container(
                                  height: 48,
                                  decoration: BoxDecoration(
                                    color: colors.primary.withValues(
                                      alpha: isDark ? 0.17 : 0.10,
                                    ),
                                    borderRadius: BorderRadius.circular(19),
                                    border: Border.all(
                                      color: colors.primary.withValues(
                                        alpha: isDark ? 0.20 : 0.18,
                                      ),
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: colors.primary.withValues(
                                          alpha: isDark ? 0.10 : 0.06,
                                        ),
                                        blurRadius: 14,
                                        spreadRadius: 1,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            Row(
                              children: List.generate(
                                icons.length,
                                (index) => buildItem(
                                  context,
                                  index,
                                  safeSelected,
                                  isOffline,
                                  names[index],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget buildItem(
    BuildContext context,
    int index,
    int selected,
    bool isOffline,
    String label,
  ) {
    final colors = Theme.of(context).colorScheme;
    final isSelected = index == selected;

    final color = isOffline
        ? colors.onSurfaceVariant.withValues(alpha: 0.40)
        : isSelected
        ? colors.primary
        : colors.onSurfaceVariant;

    return Expanded(
      child: InkWell(
        onTap: isOffline ? null : () => open(context, index),
        borderRadius: BorderRadius.circular(20),
        splashColor: colors.primary.withValues(alpha: 0.08),
        highlightColor: colors.primary.withValues(alpha: 0.04),
        child: SizedBox(
          height: 66,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedScale(
                scale: isSelected && !isOffline ? 1.10 : 1.0,
                duration: const Duration(milliseconds: 250),
                curve: Curves.easeOutBack,
                child: Icon(
                  icons[index],
                  color: color,
                  size: 23,
                  fill: isSelected ? 1 : 0,
                ),
              ),
              const SizedBox(height: 3),
              AnimatedDefaultTextStyle(
                duration: const Duration(milliseconds: 250),
                curve: Curves.easeInOut,
                style: TextStyle(
                  color: color,
                  fontSize: 10.5,
                  fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                ),
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
