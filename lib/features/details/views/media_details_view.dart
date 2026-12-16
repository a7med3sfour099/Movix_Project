import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:movixapp/Widgets/details_scaffold.dart';
import 'package:movixapp/Widgets/underline_tabs.dart';
import 'package:movixapp/core/localization/locale_cubit.dart';
import 'package:movixapp/features/details/cubit/media_details_cubit.dart';
import 'package:movixapp/features/details/cubit/media_details_state.dart';
import 'package:movixapp/features/details/cubit/related_media_cubit.dart';
import 'package:movixapp/features/details/data/media_details.dart';
import 'package:movixapp/features/details/widgets/cast_grid.dart';
import 'package:movixapp/features/details/widgets/media_about_tab.dart';
import 'package:movixapp/features/details/widgets/media_action_bar.dart';
import 'package:movixapp/features/details/widgets/media_details_skeleton.dart';
import 'package:movixapp/features/details/widgets/media_header.dart';
import 'package:movixapp/features/details/widgets/related_media_tab.dart';
import 'package:movixapp/features/details/widgets/trailer_section.dart';
import 'package:movixapp/features/details/widgets/watch_section.dart';
import 'package:movixapp/l10n/app_localizations.dart';

class MediaDetailsView extends StatelessWidget {
  final int id;
  final String type;
  final MediaDetailsCubit? cubit;
  final FirebaseAuth? firebaseAuth;

  const MediaDetailsView({
    super.key,
    required this.id,
    this.type = 'movie',
    this.cubit,
    this.firebaseAuth,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    final child = BlocListener<MediaDetailsCubit, MediaDetailsState>(
      listenWhen: (previous, current) =>
          previous.details != current.details ||
          previous.selectedTab != current.selectedTab,
      listener: (context, state) {
        final details = state.details;
        if (details == null) return;

        final relatedCubit = context.read<RelatedMediaCubit>();

        final shouldReload =
            relatedCubit.state.hasLoaded ||
            relatedCubit.state.loading ||
            state.selectedTab == 1;

        relatedCubit.updateDetails(details, reload: shouldReload);

        // If details are unchanged but the user just opened Related,
        // load them for the first time.
        if (state.selectedTab == 1 &&
            !relatedCubit.state.hasLoaded &&
            !relatedCubit.state.loading) {
          relatedCubit.load();
        }
      },
      child: BlocListener<LocaleCubit, Locale>(
        listenWhen: (previous, current) =>
            previous.languageCode != current.languageCode,
        listener: (context, locale) {
          context.read<MediaDetailsCubit>().load();
        },
        child: BlocBuilder<MediaDetailsCubit, MediaDetailsState>(
          builder: (context, state) {
            final details = state.details;

            return DetailsScaffold(
              title: type == 'tv' ? l10n.tvShowDetails : l10n.movieDetails,
              loading: state.loading,
              loadingBody: const MediaDetailsSkeleton(),
              error: state.error,
              onRetry: () => context.read<MediaDetailsCubit>().load(),
              body: details == null
                  ? null
                  : _DetailsBody(
                      details: details,
                      selectedTab: state.selectedTab,
                      onTabSelected: context
                          .read<MediaDetailsCubit>()
                          .selectTab,
                      firebaseAuth: firebaseAuth,
                    ),
            );
          },
        ),
      ),
    );

    final mediaDetailsChild = cubit != null
        ? BlocProvider<MediaDetailsCubit>.value(value: cubit!, child: child)
        : BlocProvider(
            create: (_) => MediaDetailsCubit(
              type: type,
              id: id,
              languageCode: () =>
                  context.read<LocaleCubit>().state.languageCode,
            )..load(),
            child: child,
          );

    return BlocProvider<RelatedMediaCubit>(
      create: (_) => RelatedMediaCubit(),
      child: mediaDetailsChild,
    );
  }
}

class _DetailsBody extends StatelessWidget {
  final MediaDetails details;
  final int selectedTab;
  final ValueChanged<int> onTabSelected;
  final FirebaseAuth? firebaseAuth;

  const _DetailsBody({
    required this.details,
    required this.selectedTab,
    required this.onTabSelected,
    this.firebaseAuth,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        MediaHeader(details: details),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
          child: MediaActionBar(details: details, firebaseAuth: firebaseAuth),
        ),
        TrailerSection(videoKey: details.trailerKey),
        const SizedBox(height: 20),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: UnderlineTabs(
            tabs: [l10n.about, l10n.related, l10n.cast],
            selectedIndex: selectedTab,
            onTap: onTabSelected,
          ),
        ),
        // Watch now sits right after About / Cast
        WatchSection(details: details),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
          child: switch (selectedTab) {
            0 => MediaAboutTab(details: details),
            1 => RelatedMediaTab(isTv: details.isTv, tvId: details.id),
            2 => CastGrid(cast: details.cast),
            _ => MediaAboutTab(details: details),
          },
        ),
      ],
    );
  }
}
