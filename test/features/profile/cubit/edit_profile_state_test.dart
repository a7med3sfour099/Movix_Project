import 'package:flutter_test/flutter_test.dart';
import 'package:movixapp/features/profile/cubit/edit_profile_state.dart';

void main() {
  group('EditProfileState', () {
    test('uses default values', () {
      const state = EditProfileState();

      expect(state.imagePath, '');
      expect(state.isLoading, isFalse);
      expect(state.error, isNull);
    });

    test('copyWith updates only supplied values', () {
      const state = EditProfileState(imagePath: '/tmp/a.jpg');

      final updated = state.copyWith(isLoading: true, error: 'Save failed');

      expect(updated.imagePath, '/tmp/a.jpg');
      expect(updated.isLoading, isTrue);
      expect(updated.error, 'Save failed');
    });

    test('copyWith preserves existing values', () {
      const state = EditProfileState(
        imagePath: '/tmp/a.jpg',
        isLoading: true,
        error: 'Error',
      );

      final updated = state.copyWith();

      expect(updated.imagePath, '/tmp/a.jpg');
      expect(updated.isLoading, isTrue);
      expect(updated.error, 'Error');
    });
  });
}
