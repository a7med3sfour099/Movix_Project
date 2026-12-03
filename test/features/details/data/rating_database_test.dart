import 'package:flutter_test/flutter_test.dart';
import 'package:movixapp/features/details/data/rating_database.dart';
import 'package:movixapp/features/profile/data/profile_database.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  group('RatingDatabase', () {
    test('returns zero when no rating exists', () async {
      final database = RatingDatabase(profileDatabase: ProfileDatabase());

      expect(await database.getRating('details-test-none', 991, 'movie'), 0);
    });

    test('saves, replaces, and removes a rating', () async {
      final database = RatingDatabase(profileDatabase: ProfileDatabase());
      const userId = 'details-test-rating';

      await database.saveRating(userId, 992, 'movie', 3);
      expect(await database.getRating(userId, 992, 'movie'), 3);

      await database.saveRating(userId, 992, 'movie', 5);
      expect(await database.getRating(userId, 992, 'movie'), 5);
      expect(await database.getRating(userId, 992, 'tv'), 0);

      await database.removeRating(userId, 992, 'movie');
      expect(await database.getRating(userId, 992, 'movie'), 0);
    });
  });
}
