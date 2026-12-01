import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:movixapp/features/actors/data/actor.dart';
import 'package:movixapp/features/actors/data/actor_sort.dart';

class ActorsFiltersState {
  final ActorGender gender;
  final ActorSort sort;

  const ActorsFiltersState({
    this.gender = ActorGender.all,
    this.sort = ActorSort.popular,
  });

  ActorsFiltersState copyWith({ActorGender? gender, ActorSort? sort}) {
    return ActorsFiltersState(
      gender: gender ?? this.gender,
      sort: sort ?? this.sort,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ActorsFiltersState &&
          runtimeType == other.runtimeType &&
          gender == other.gender &&
          sort == other.sort;

  @override
  int get hashCode => gender.hashCode ^ sort.hashCode;
}

class ActorsFiltersCubit extends Cubit<ActorsFiltersState> {
  ActorsFiltersCubit(ActorSort initialSort)
    : super(ActorsFiltersState(sort: initialSort));

  void setGender(ActorGender gender) => emit(state.copyWith(gender: gender));
  void setSort(ActorSort sort) => emit(state.copyWith(sort: sort));
}
