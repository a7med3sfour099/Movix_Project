import 'package:flutter_test/flutter_test.dart';
import 'package:movixapp/features/details/cubit/trailer_player_state.dart';

void main() {
  test('TrailerPlayerState stores debug text', () {
    const state = TrailerPlayerState(debugText: 'ready');
    expect(state.debugText, 'ready');
  });

  test('TrailerPlayerState defaults debug text to empty', () {
    const state = TrailerPlayerState();
    expect(state.debugText, '');
  });
}
