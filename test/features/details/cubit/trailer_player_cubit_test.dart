import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:movixapp/features/details/cubit/trailer_player_cubit.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';

class MockYoutubePlayerController extends Mock
    implements YoutubePlayerController {}

void main() {
  group('TrailerPlayerCubit', () {
    late MockYoutubePlayerController controller;

    setUp(() {
      controller = MockYoutubePlayerController();

      when(() => controller.close()).thenAnswer((_) async {});
    });

    test('uses the injected YouTube controller', () async {
      final cubit = TrailerPlayerCubit('abc123xyz', controller: controller);

      expect(cubit.controller, same(controller));

      await cubit.close();
    });

    test('closes the YouTube controller when cubit closes', () async {
      final cubit = TrailerPlayerCubit('abc123xyz', controller: controller);

      await cubit.close();

      verify(() => controller.close()).called(1);
    });
  });
}
