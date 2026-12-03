import 'package:flutter_test/flutter_test.dart';
import 'package:movixapp/core/network/tmdb_config.dart';
import 'package:movixapp/features/actors/data/actor.dart';

void main() {
  group('Actor.fromJson', () {
    test('parses actor data correctly', () {
      final actor = Actor.fromJson({
        'id': 10,
        'name': 'Test Actor',
        'profile_path': '/actor.jpg',
        'known_for_department': 'Acting',
        'gender': 1,
        'popularity': 25.5,
        'known_for': [
          {'title': 'Movie One'},
          {'name': 'TV Show One'},
          {'title': ''},
          {'title': 123},
          {},
        ],
      });

      expect(actor.id, 10);
      expect(actor.name, 'Test Actor');
      expect(actor.image, '${TmdbConfig.imageBaseUrl}/w342/actor.jpg');
      expect(actor.department, 'Acting');
      expect(actor.gender, 1);
      expect(actor.popularity, 25.5);
      expect(actor.knownFor, ['Movie One', 'TV Show One']);
    });

    test('uses defaults when optional values are missing', () {
      final actor = Actor.fromJson({'id': 20, 'name': 'Another Actor'});

      expect(actor.name, 'Another Actor');
      expect(actor.image, isNull);
      expect(actor.department, '');
      expect(actor.gender, 0);
      expect(actor.popularity, 0.0);
      expect(actor.knownFor, isEmpty);
    });

    test('ignores empty profile path', () {
      final actor = Actor.fromJson({
        'id': 30,
        'name': 'No Image',
        'profile_path': '',
      });

      expect(actor.image, '');
    });
  });

  group('Actor.matches', () {
    const femaleActor = Actor(
      id: 1,
      name: 'Female Actor',
      department: 'Acting',
      gender: 1,
      popularity: 10,
      knownFor: [],
    );

    const maleActor = Actor(
      id: 2,
      name: 'Male Actor',
      department: 'Acting',
      gender: 2,
      popularity: 10,
      knownFor: [],
    );

    const unknownActor = Actor(
      id: 3,
      name: 'Unknown Actor',
      department: 'Acting',
      gender: 0,
      popularity: 10,
      knownFor: [],
    );

    test('all filter matches every actor', () {
      expect(femaleActor.matches(ActorGender.all), isTrue);
      expect(maleActor.matches(ActorGender.all), isTrue);
      expect(unknownActor.matches(ActorGender.all), isTrue);
    });

    test('female filter matches only female actors', () {
      expect(femaleActor.matches(ActorGender.female), isTrue);
      expect(maleActor.matches(ActorGender.female), isFalse);
      expect(unknownActor.matches(ActorGender.female), isFalse);
    });

    test('male filter matches only male actors', () {
      expect(maleActor.matches(ActorGender.male), isTrue);
      expect(femaleActor.matches(ActorGender.male), isFalse);
      expect(unknownActor.matches(ActorGender.male), isFalse);
    });
  });
}
