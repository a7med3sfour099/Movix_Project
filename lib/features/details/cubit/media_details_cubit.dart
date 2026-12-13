import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:movixapp/features/details/data/details_api.dart';
import 'package:movixapp/core/network/result.dart';

import 'media_details_state.dart';

class MediaDetailsCubit extends Cubit<MediaDetailsState> {
  final String type;
  final int id;
  final DetailsApi _api;

  MediaDetailsCubit({
    required this.type,
    required this.id,
    DetailsApi? api,
    String Function()? languageCode,
  }) : _api = api ?? DetailsApi(languageCode: languageCode),
       super(const MediaDetailsState(loading: true));

  void selectTab(int index) {
    if (state.selectedTab != index) {
      emit(state.copyWith(selectedTab: index));
    }
  }

  Future<void> load() async {
    emit(state.copyWith(loading: true, clearError: true, clearDetails: true));

    final result = await _api.getDetails(type, id);

    if (isClosed) return;

    switch (result) {
      case Success(:final data):
        emit(state.copyWith(details: data, loading: false, clearError: true));

      case Failure(:final exception):
        emit(state.copyWith(loading: false, error: exception));
    }
  }
}
