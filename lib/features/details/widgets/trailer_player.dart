
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/services.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';
import 'package:movixapp/core/constants/app_colors.dart';
import 'package:movixapp/features/details/cubit/trailer_player_cubit.dart';

// Plays YouTube videos in the app with fullscreen support
class TrailerPlayer extends StatelessWidget {
  final String videoKey;

  const TrailerPlayer({super.key, required this.videoKey});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => TrailerPlayerCubit(videoKey),
      child: const _TrailerPlayerView(),
    );
  }
}

class _TrailerPlayerView extends StatelessWidget {
  const _TrailerPlayerView();

  @override
  Widget build(BuildContext context) {
    final controller = context.read<TrailerPlayerCubit>().controller;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final borderColor = isDark ? AppColors.border : LightColors.border;
    final playerBackground = isDark
        ? AppColors.quaternary
        : LightColors.inputSurface;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: borderColor),
          ),
          clipBehavior: Clip.antiAlias,
          child: YoutubePlayerScaffold(
            controller: controller,
            aspectRatio: 16 / 9,
            backgroundColor: playerBackground,
            // Keep the app portrait-only, even inside and after fullscreen.
            defaultOrientations: const [
              DeviceOrientation.portraitUp,
              DeviceOrientation.portraitDown,
            ],
            fullscreenOrientations: const [
              DeviceOrientation.portraitUp,
              DeviceOrientation.portraitDown,
            ],
            // Stops accidental fullscreen from a vertical drag on the player.
            enableFullScreenOnVerticalDrag: false,
            builder: (context, player) => player,
          ),
        ),
        const SizedBox(height: 8),
      ],
    );
  }
}
