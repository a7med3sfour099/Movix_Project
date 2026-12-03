import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:movixapp/features/details/data/details_api.dart';
import 'media_details_state.dart';

class MediaDetailsCubit extends Cubit<MediaDetailsState> {
  final String type;
  final int id;
  final DetailsApi _api;

  MediaDetailsCubit({
    required this.type,
    required this.id,
    DetailsApi? api,
  }) : _api = api ?? DetailsApi(),
       super(const MediaDetailsState(loading: true));

  void selectTab(int index) {
    if (state.selectedTab != index) {
      emit(state.copyWith(selectedTab: index));
    }
  }

  Future<void> load() async {
    emit(state.copyWith(loading: true, clearError: true, clearDetails: true));
    try {
      final details = await _api.getDetails(type, id);
      if (isClosed) return;
      emit(state.copyWith(details: details, loading: false, clearError: true));
    } catch (e) {
      if (isClosed) return;
      emit(
        state.copyWith(
          loading: false,
          error: 'Something went wrong, try again',
        ),
      );
    }
  }
}
