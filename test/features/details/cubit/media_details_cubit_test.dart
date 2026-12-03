import 'package:flutter_test/flutter_test.dart';
import 'package:movixapp/features/details/cubit/media_details_cubit.dart';
import 'package:movixapp/features/details/cubit/media_details_state.dart';
import 'package:movixapp/features/details/data/details_api.dart';
import 'package:movixapp/features/details/data/media_details.dart';

class FakeDetailsApi extends DetailsApi {
  FakeDetailsApi(this.result, {this.error});

  final MediaDetails result;
  final Object? error;
  String? requestedType;
  int? requestedId;

  @override
  Future<MediaDetails> getDetails(String type, int id) async {
    requestedType = type;
    requestedId = id;
    if (error != null) throw error!;
    return result;
  }
}

const _details = MediaDetails(
  id: 12,
  type: 'movie',
  title: 'Test title',
  overview: '',
  date: '',
  year: '',
  runtime: '',
  rating: '7.0',
  rawRating: 7,
  voteCount: 0,
  certification: '',
  language: '',
  genres: [],
  poster: null,
  backdrop: null,
  trailerKey: null,
  cast: [],
  status: '',
);

void main() {
  group('MediaDetailsCubit', () {
    test('loads media details and emits the result', () async {
      final api = FakeDetailsApi(_details);
      final cubit = MediaDetailsCubit(type: 'movie', id: 12, api: api);
      final states = expectLater(
        cubit.stream,
        emitsInOrder([
          isA<MediaDetailsState>().having((state) => state.loading, 'loading', true),
          isA<MediaDetailsState>()
              .having((state) => state.loading, 'loading', false)
              .having((state) => state.details, 'details', _details),
        ]),
      );

      await cubit.load();
      await states;

      expect(api.requestedType, 'movie');
      expect(api.requestedId, 12);
      await cubit.close();
    });

    test('emits a user-facing error when loading fails', () async {
      final cubit = MediaDetailsCubit(
        type: 'tv',
        id: 13,
        api: FakeDetailsApi(_details, error: Exception('offline')),
      );
      final states = expectLater(
        cubit.stream,
        emitsInOrder([
          isA<MediaDetailsState>().having((state) => state.loading, 'loading', true),
          isA<MediaDetailsState>()
              .having((state) => state.loading, 'loading', false)
              .having(
                (state) => state.error,
                'error',
                'Something went wrong, try again',
              ),
        ]),
      );

      await cubit.load();
      await states;
      await cubit.close();
    });

    test('updates selected tab only when it changes', () async {
      final cubit = MediaDetailsCubit(
        type: 'movie',
        id: 12,
        api: FakeDetailsApi(_details),
      );
      final states = expectLater(
        cubit.stream,
        emitsInOrder([
          isA<MediaDetailsState>().having((state) => state.selectedTab, 'tab', 1),
        ]),
      );

      cubit.selectTab(0);
      cubit.selectTab(1);
      await states;
      expect(cubit.state.selectedTab, 1);
      await cubit.close();
    });
  });
}
