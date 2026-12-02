import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:movixapp/features/library/cubit/library_cubit.dart';
import 'package:movixapp/features/library/data/library_filter.dart';
import 'library_view_state.dart';

class LibraryViewCubit extends Cubit<LibraryViewState> {
  LibraryViewCubit({
    required LibraryCubit library,
    LibraryTab? initialTab,
    MediaFilter initialFilter = MediaFilter.all,
  }) : _library = library,
       pageController = PageController(
         initialPage: _initialTab(library, initialTab).index,
       ),
       super(
         LibraryViewState(
           selectedTab: _initialTab(library, initialTab),
           filters: {
             for (final tab in LibraryTab.values)
               tab: tab == _initialTab(library, initialTab)
                   ? initialFilter
                   : MediaFilter.all,
           },
         ),
       );

  final LibraryCubit _library;
  final PageController pageController;
  bool _animating = false;

  static LibraryTab _initialTab(LibraryCubit library, LibraryTab? initialTab) {
    if (initialTab != null) return initialTab;
    final tabs = LibraryTab.values;
    final index = library.state.selectedTab.clamp(0, tabs.length - 1).toInt();
    return tabs[index];
  }

  Future<void> goToTab(LibraryTab tab) async {
    if (state.selectedTab != tab) {
      emit(state.copyWith(selectedTab: tab));
    }
    _library.selectTab(tab.index);
    if (!pageController.hasClients) return;

    _animating = true;
    try {
      await pageController.animateToPage(
        tab.index,
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOut,
      );
    } finally {
      _animating = false;
    }
  }

  void pageChanged(int index) {
    if (_animating) return;
    final tab = LibraryTab.values[index];
    if (state.selectedTab == tab) return;
    emit(state.copyWith(selectedTab: tab));
    _library.selectTab(index);
  }

  void setFilter(LibraryTab tab, MediaFilter filter) {
    if (state.filters[tab] == filter) return;
    emit(
      state.copyWith(
        filters: Map.unmodifiable({...state.filters, tab: filter}),
      ),
    );
  }

  @override
  Future<void> close() {
    pageController.dispose();
    return super.close();
  }
}
