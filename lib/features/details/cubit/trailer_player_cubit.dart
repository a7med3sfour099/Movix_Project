import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';
import 'trailer_player_state.dart';

class TrailerPlayerCubit extends Cubit<TrailerPlayerState> {
  TrailerPlayerCubit(String videoKey)
    : controller = YoutubePlayerController.fromVideoId(
        videoId: videoKey,
        autoPlay: false,
        params: const YoutubePlayerParams(
          // YouTube rejects embeds whose origin is youtube.com (error 152).
          origin: 'https://www.youtube-nocookie.com',
          showFullscreenButton: true,
          strictRelatedVideos: true,
          enableCaption: true,
        ),
      ),
      super(TrailerPlayerState(debugText: 'key: $videoKey')) {
    controller.listen((value) {
      if (isClosed) return;
      emit(
        TrailerPlayerState(
          debugText:
              'key: $videoKey | state: ${value.playerState}'
              '${value.hasError ? ' | error: ${value.error}' : ''}',
        ),
      );
    });
  }

  final YoutubePlayerController controller;

  @override
  Future<void> close() async {
    await controller.close();
    return super.close();
  }
}
