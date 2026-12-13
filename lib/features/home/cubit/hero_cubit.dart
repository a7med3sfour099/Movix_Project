import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:movixapp/core/data/media_repository.dart';
import 'package:movixapp/core/network/result.dart';
import 'package:movixapp/features/home/cubit/hero_state.dart';
import 'package:movixapp/features/home/data/movie_details.dart';

typedef MovieFetcher = Future<Result<Movie>> Function(String name, String year);

class HeroCubit extends Cubit<HeroState> {
  HeroCubit({MovieFetcher? findMovie})
    : _findMovie = findMovie ?? MediaRepository.instance.findMovie,
      super(HeroInitial());

  final MovieFetcher _findMovie;

  int _requestId = 0;

  Future<void> loadMovie() async {
    final requestId = ++_requestId;
    emit(HeroLoading());
    final result = await _findMovie('The Odyssey', '2026');
    if (isClosed || requestId != _requestId) return;
    switch (result) {
      case Success(:final data):
        emit(HeroLoaded(data));
      case Failure(:final exception):
        emit(HeroFailure(exception));
    }
  }
}
