import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';

enum InternetErrorType { noConnection, unknown }

class InternetState {
  final bool isConnected;
  final bool isLoading;
  final bool showOfflineScreen;
  final InternetErrorType? errorType;

  const InternetState({
    this.isConnected = true,
    this.isLoading = false,
    this.showOfflineScreen = false,
    this.errorType,
  });

  InternetState copyWith({
    bool? isConnected,
    bool? isLoading,
    bool? showOfflineScreen,
    InternetErrorType? errorType,
    bool clearError = false,
  }) {
    return InternetState(
      isConnected: isConnected ?? this.isConnected,
      isLoading: isLoading ?? this.isLoading,
      showOfflineScreen: showOfflineScreen ?? this.showOfflineScreen,
      errorType: clearError ? null : errorType ?? this.errorType,
    );
  }
}

class InternetCubit extends Cubit<InternetState> with WidgetsBindingObserver {
  bool _isCurrentCheck(int checkId) {
    return !isClosed && _isAppResumed && checkId == _checkId;
  }

  InternetCubit({
    InternetConnection? connection,
    this._checkDelay = const Duration(seconds: 5),
    this._offlineRetryDelay = const Duration(seconds: 3),
  }) : _connection = connection ?? InternetConnection(),
       super(const InternetState()) {
    WidgetsBinding.instance.addObserver(this);
    _checkInitialConnection();

    _subscription = _connection.onStatusChange.listen((status) {
      if (!_isAppResumed || isClosed) return;

      if (status == InternetStatus.disconnected) {
        _scheduleOfflineCheck();
      } else if (status == InternetStatus.connected) {
        _offlineTimer?.cancel();
        _checkId++;

        emit(
          state.copyWith(
            isConnected: true,
            isLoading: false,
            showOfflineScreen: false,
            clearError: true,
          ),
        );
      }
    });
  }

  final InternetConnection _connection;
  final Duration _checkDelay;
  final Duration _offlineRetryDelay;

  late final StreamSubscription<InternetStatus> _subscription;

  Timer? _offlineTimer;
  int _checkId = 0;
  bool _isAppResumed = true;

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive ||
        state == AppLifecycleState.hidden) {
      _isAppResumed = false;
      _offlineTimer?.cancel();
      _checkId++;
    } else if (state == AppLifecycleState.resumed) {
      _isAppResumed = true;
      _offlineTimer?.cancel();
      _checkId++;

      emit(
        this.state.copyWith(
          showOfflineScreen: false,
          isLoading: false,
          clearError: true,
        ),
      );

      _scheduleOfflineCheck();
    }
  }

  void dismissOfflineScreen() {
    if (isClosed) return;
    emit(state.copyWith(showOfflineScreen: false));
  }

  void _scheduleOfflineCheck() {
    if (isClosed || !_isAppResumed) return;
    _offlineTimer?.cancel();
    final currentCheck = ++_checkId;

    _offlineTimer = Timer(_checkDelay, () async {
      try {
        var connected = await _connection.hasInternetAccess;

        if (isClosed || currentCheck != _checkId) return;

        // Confirm the connection status one more time.
        if (!connected) {
          await Future.delayed(_offlineRetryDelay);

          if (isClosed || currentCheck != _checkId) return;

          connected = await _connection.hasInternetAccess;
        }

        if (isClosed || currentCheck != _checkId) return;

        emit(
          state.copyWith(
            isConnected: connected,
            isLoading: false,
            showOfflineScreen: !connected,
            clearError: connected,
          ),
        );
      } catch (_) {
        if (isClosed || currentCheck != _checkId) return;

        emit(
          state.copyWith(
            isConnected: false,
            isLoading: false,
            showOfflineScreen: true,
            errorType: InternetErrorType.unknown,
          ),
        );
      }
    });
  }

  Future<void> _checkInitialConnection() async {
    final checkId = _checkId;

    try {
      final connected = await _connection.hasInternetAccess;

      if (!_isCurrentCheck(checkId)) return;

      if (connected) {
        emit(
          state.copyWith(
            isConnected: true,
            isLoading: false,
            showOfflineScreen: false,
            clearError: true,
          ),
        );
      } else {
        _scheduleOfflineCheck();
      }
    } catch (_) {
      if (!_isCurrentCheck(checkId)) return;

      emit(
        state.copyWith(
          isConnected: false,
          isLoading: false,
          showOfflineScreen: true,
          errorType: InternetErrorType.unknown,
        ),
      );
    }
  }

  Future<void> checkConnection() async {
    if (isClosed || !_isAppResumed) return;

    _offlineTimer?.cancel();

    final currentCheck = ++_checkId;

    emit(state.copyWith(isLoading: true, clearError: true));

    try {
      await Future.delayed(_checkDelay);

      if (!_isCurrentCheck(currentCheck)) return;

      final connected = await _connection.hasInternetAccess;

      if (!_isCurrentCheck(currentCheck)) return;

      emit(
        state.copyWith(
          isConnected: connected,
          isLoading: false,
          showOfflineScreen: !connected,
          errorType: connected ? null : InternetErrorType.noConnection,
          clearError: connected,
        ),
      );
    } catch (_) {
      if (!_isCurrentCheck(currentCheck)) return;

      emit(
        state.copyWith(
          isConnected: false,
          isLoading: false,
          showOfflineScreen: true,
          errorType: InternetErrorType.unknown,
        ),
      );
    }
  }

  @override
  Future<void> close() async {
    _checkId++;
    _offlineTimer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    await _subscription.cancel();
    await super.close();
  }
}
