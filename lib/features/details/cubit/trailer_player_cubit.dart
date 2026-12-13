import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';

class TrailerPlayerCubit extends Cubit<void> {
  TrailerPlayerCubit(String videoKey, {YoutubePlayerController? controller})
    : controller =
          controller ??
          YoutubePlayerController.fromVideoId(
            videoId: videoKey,
            autoPlay: false,
            params: const YoutubePlayerParams(
              origin: 'https://www.youtube-nocookie.com',
              showFullscreenButton: true,
              strictRelatedVideos: true,
              enableCaption: true,
            ),
          ),
      super(null);

  final YoutubePlayerController controller;

  @override
  Future<void> close() async {
    await controller.close();
    return super.close();
  }
}
