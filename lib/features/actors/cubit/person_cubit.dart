import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:movixapp/core/network/app_exceptions.dart';
import 'package:movixapp/core/network/result.dart';
import 'package:movixapp/features/actors/data/actors_repository.dart';
import 'package:movixapp/features/actors/data/person_details.dart';

class PersonState {
  final bool loading;
  final AppException? error;
  final PersonDetails? person;

  const PersonState({this.loading = false, this.error, this.person});
}

class PersonCubit extends Cubit<PersonState> {
  final int id;
  final ActorsRepository _repository;

  PersonCubit(this.id, {ActorsRepository? repository})
    : _repository = repository ?? ActorsRepository(),
      super(const PersonState(loading: true));

  Future<void> load() async {
    emit(const PersonState(loading: true));
    try {
      final result = await _repository.getPerson(id);
      if (isClosed) return;
      switch (result) {
        case Success<PersonDetails>(:final data):
          emit(PersonState(person: data));
        case Failure<PersonDetails>(:final exception):
          emit(PersonState(error: exception));
      }
    } catch (e) {
      if (isClosed) return;
      emit(
        PersonState(
          error: UnknownException(
            debugMessage: e.toString(),
            cause: e,
          ),
        ),
      );
    }
  }
}
