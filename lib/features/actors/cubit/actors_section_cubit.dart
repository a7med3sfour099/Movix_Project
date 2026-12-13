import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:movixapp/core/network/app_exceptions.dart';
import 'package:movixapp/core/network/result.dart';
import 'package:movixapp/features/actors/data/actors_repository.dart';

class ActorSectionState {
  final bool loading;
  final AppException? error;
  final ActorsPage? data;

  const ActorSectionState({this.loading = false, this.error, this.data});
}

class ActorSectionCubit extends Cubit<ActorSectionState> {
  final ActorsRepository _repository;
  final String path;

  ActorSectionCubit(this._repository, this.path)
    : super(const ActorSectionState(loading: true)) {
    load();
  }

  Future<void> load() async {
    emit(const ActorSectionState(loading: true));

    try {
      final result = await _repository.getPage(path);

      if (isClosed) return;

      switch (result) {
        case Success<ActorsPage>(:final data):
          emit(ActorSectionState(data: data));

        case Failure<ActorsPage>(:final exception):
          emit(ActorSectionState(error: exception));
      }
    } catch (error) {
      if (isClosed) return;

      emit(
        ActorSectionState(
          error: UnknownException(debugMessage: error.toString(), cause: error),
        ),
      );
    }
  }
}
