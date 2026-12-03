import 'package:movixapp/core/constants/api_endpoints.dart';
import 'package:movixapp/core/network/api_service.dart';
import 'package:movixapp/core/network/result.dart';
import 'package:movixapp/features/actors/data/actor.dart';
import 'package:movixapp/features/actors/data/person_details.dart';

typedef ActorsPage = ({List<Actor> items, bool hasMore, int nextPage});

class ActorsRepository {
  ActorsRepository({ApiService? apiService})
    : _api = apiService ?? ApiService.instance;

  final ApiService _api;

  Future<Result<ActorsPage>> getPage(
    String path, {
    int page = 1,
    ActorGender gender = ActorGender.all,
    int minItems = 12,
  }) async {
    final items = <Actor>[];
    final seenIds = <int>{};

    var current = page;
    var hasMore = true;
    var requests = 0;

    while (items.length < minItems && hasMore && requests < 5) {
      final result = await _api.get<ActorsPage>(
        path,
        query: {'page': current, 'include_adult': false},
        parser: (json) {
          final data = json as Map<String, dynamic>;
          final results = data['results'] as List;

          final actors = <Actor>[];

          for (final raw in results) {
            final actorData = raw as Map<String, dynamic>;

            if (actorData['profile_path'] == null) continue;

            final actor = Actor.fromJson(actorData);

            if (actor.department != 'Acting') continue;
            if (!actor.matches(gender)) continue;

            actors.add(actor);
          }

          final totalPages = (data['total_pages'] as num?)?.toInt() ?? 1;
          final currentPage = (data['page'] as num?)?.toInt() ?? current;

          return (
            items: actors,
            hasMore: currentPage < totalPages && currentPage < 500,
            nextPage: currentPage + 1,
          );
        },
      );

      switch (result) {
        case Success(:final data):
          for (final actor in data.items) {
            if (seenIds.add(actor.id)) {
              items.add(actor);
            }
          }

          current = data.nextPage;
          hasMore = data.hasMore;

        case Failure(:final exception):
          return Failure(exception);
      }

      requests++;
    }

    return Success((
      items: items,
      hasMore: hasMore && items.isNotEmpty,
      nextPage: current,
    ));
  }

  Future<Result<PersonDetails>> getPerson(int id) {
    return _api.get<PersonDetails>(
      ApiEndpoints.actorDetails(id),
      query: {'append_to_response': 'images,combined_credits'},
      parser: (json) => PersonDetails.fromJson(json as Map<String, dynamic>),
    );
  }
}
