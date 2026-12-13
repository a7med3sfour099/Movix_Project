import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:movixapp/core/network/result.dart';
import 'package:movixapp/features/home/cubit/section_state.dart';
import 'package:movixapp/features/home/data/media_item.dart';

class SectionCubit extends Cubit<SectionState> {
  final Future<Result<List<MediaItem>>> Function() fetch;

  SectionCubit(this.fetch) : super(const SectionInitial());

  int _requestId = 0;

  Future<void> loadItems() async {
    final requestId = ++_requestId;

    emit(const SectionLoading());

    final result = await fetch();

    if (isClosed || requestId != _requestId) return;

    switch (result) {
      case Success(:final data):
        emit(SectionLoaded(data));

      case Failure(:final exception):
        emit(SectionFailure(exception));
    }
  }
}
