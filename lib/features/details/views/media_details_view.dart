import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:movixapp/Widgets/details_scaffold.dart';
import 'package:movixapp/Widgets/underline_tabs.dart';
import 'package:movixapp/features/details/cubit/media_details_cubit.dart';
import 'package:movixapp/features/details/cubit/media_details_state.dart';
import 'package:movixapp/features/details/data/media_details.dart';
import 'package:movixapp/features/details/widgets/cast_grid.dart';
import 'package:movixapp/features/details/widgets/media_about_tab.dart';
import 'package:movixapp/features/details/widgets/media_action_bar.dart';
import 'package:movixapp/features/details/widgets/media_header.dart';
import 'package:movixapp/features/details/widgets/trailer_section.dart';
import 'package:movixapp/features/details/widgets/watch_section.dart';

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
    final child = BlocBuilder<MediaDetailsCubit, MediaDetailsState>(
      builder: (context, state) {
        final details = state.details;
        return DetailsScaffold(
          title: type == 'tv' ? 'TV Show Details' : 'Movie Details',
          loading: state.loading,
          error: state.error,
          onRetry: () => context.read<MediaDetailsCubit>().load(),
          body: details == null
              ? null
              : _DetailsBody(
                  details: details,
                  selectedTab: state.selectedTab,
                  onTabSelected: context.read<MediaDetailsCubit>().selectTab,
                  firebaseAuth: firebaseAuth,
                ),
        );
      },
    );
    return cubit == null
        ? BlocProvider(
            create: (_) => MediaDetailsCubit(type: type, id: id)..load(),
            child: child,
          )
        : BlocProvider<MediaDetailsCubit>.value(value: cubit!, child: child);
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
    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        MediaHeader(details: details),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
          child: MediaActionBar(
            details: details,
            firebaseAuth: firebaseAuth,
          ),
        ),
        TrailerSection(videoKey: details.trailerKey),
        const SizedBox(height: 20),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: UnderlineTabs(
            tabs: const ['About', 'Cast'],
            selectedIndex: selectedTab,
            onTap: onTabSelected,
          ),
        ),
        // Watch now sits right after About / Cast
        WatchSection(details: details),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
          child: selectedTab == 0
              ? MediaAboutTab(details: details)
              : CastGrid(cast: details.cast),
        ),
      ],
    );
  }
}
