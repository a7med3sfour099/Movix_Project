import 'package:flutter_bloc/flutter_bloc.dart';

class ProfileTabCubit extends Cubit<int> {
  ProfileTabCubit() : super(0);
  void select(int index) => emit(index);
}
