import 'package:flutter_test/flutter_test.dart';
import 'package:movixapp/features/details/data/cast_member.dart';

void main() {
  group('CastMember.fromJson', () {
    test('parses character name and optional image', () {
      final member = CastMember.fromJson({
        'id': 42,
        'name': 'Actor Name',
        'character': 'Lead',
        'profile_path': '/profile.jpg',
      });

      expect(member.id, 42);
      expect(member.name, 'Actor Name');
      expect(member.character, 'Lead');
      expect(member.image, isNotNull);
    });

    test('uses the first TV role when character is absent', () {
      final member = CastMember.fromJson({
        'id': 7,
        'name': 'TV Actor',
        'roles': [
          {'character': 'Detective'},
          {'character': 'Narrator'},
        ],
      });

      expect(member.character, 'Detective');
      expect(member.image, isNull);
    });

    test('handles missing name and roles', () {
      final member = CastMember.fromJson({'id': 8});

      expect(member.name, '');
      expect(member.character, '');
    });
  });
}
