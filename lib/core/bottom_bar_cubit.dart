import 'package:flutter_bloc/flutter_bloc.dart';

class BottomBarCubit extends Cubit<int> {
  BottomBarCubit() : super(0);
  int previousIndex = 0;

  void selectItem(int index) {
    previousIndex = state;
    emit(index);
  }
}
