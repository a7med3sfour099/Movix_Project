import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';
import 'package:mocktail/mocktail.dart';
import 'package:movixapp/core/network/internet_cubit.dart';

class MockInternetConnection extends Mock implements InternetConnection {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late MockInternetConnection mockConnection;
  late StreamController<InternetStatus> statusController;
  late InternetCubit cubit;

  InternetCubit? cubitOrNull;

  void createCubit({Future<bool> Function()? connectionResult}) {
    when(
      () => mockConnection.onStatusChange,
    ).thenAnswer((_) => statusController.stream);

    when(
      () => mockConnection.hasInternetAccess,
    ).thenAnswer((_) => connectionResult?.call() ?? Future.value(true));

    cubit = InternetCubit(
      connection: mockConnection,
      checkDelay: Duration.zero,
      offlineRetryDelay: Duration.zero,
    );

    cubitOrNull = cubit;
  }

  setUp(() {
    mockConnection = MockInternetConnection();
    statusController = StreamController<InternetStatus>.broadcast();
    cubitOrNull = null;
  });

  tearDown(() async {
    if (cubitOrNull != null && !cubitOrNull!.isClosed) {
      await cubitOrNull!.close();
    }

    if (!statusController.isClosed) {
      await statusController.close();
    }
  });

  group('InternetState', () {
    test('should have correct default values', () {
      const state = InternetState();

      expect(state.isConnected, isTrue);
      expect(state.isLoading, isFalse);
      expect(state.showOfflineScreen, isFalse);
      expect(state.errorMessage, isNull);
    });

    test('copyWith should update state values', () {
      const state = InternetState();

      final updated = state.copyWith(
        isConnected: false,
        isLoading: true,
        showOfflineScreen: true,
        errorMessage: 'Connection lost',
      );

      expect(updated.isConnected, isFalse);
      expect(updated.isLoading, isTrue);
      expect(updated.showOfflineScreen, isTrue);
      expect(updated.errorMessage, 'Connection lost');
    });

    test('copyWith should preserve existing values', () {
      const state = InternetState(
        isConnected: false,
        isLoading: true,
        showOfflineScreen: true,
        errorMessage: 'Connection lost',
      );

      final updated = state.copyWith();

      expect(updated.isConnected, isFalse);
      expect(updated.isLoading, isTrue);
      expect(updated.showOfflineScreen, isTrue);
      expect(updated.errorMessage, 'Connection lost');
    });

    test('copyWith should clear error when clearError is true', () {
      const state = InternetState(errorMessage: 'Connection lost');

      final updated = state.copyWith(clearError: true);

      expect(updated.errorMessage, isNull);
    });
  });

  group('InternetCubit', () {
    test('should start with default state', () async {
      createCubit();

      expect(cubit.state.isConnected, isTrue);
      expect(cubit.state.isLoading, isFalse);
      expect(cubit.state.showOfflineScreen, isFalse);

      await Future<void>.delayed(Duration.zero);
    });

    test(
      'should keep connected state when initial connection succeeds',
      () async {
        createCubit();

        await Future<void>.delayed(Duration.zero);

        expect(cubit.state.isConnected, isTrue);
        expect(cubit.state.showOfflineScreen, isFalse);
      },
    );

    test('should show offline screen after disconnected status', () async {
      createCubit(connectionResult: () async => false);

      await Future<void>.delayed(Duration.zero);

      statusController.add(InternetStatus.disconnected);

      await Future<void>.delayed(const Duration(milliseconds: 20));

      expect(cubit.state.isConnected, isFalse);
      expect(cubit.state.showOfflineScreen, isTrue);
    });

    test(
      'should restore connection when connected status is received',
      () async {
        createCubit(connectionResult: () async => false);

        await Future<void>.delayed(Duration.zero);

        statusController.add(InternetStatus.connected);

        expect(cubit.state.isConnected, isTrue);
        expect(cubit.state.isLoading, isFalse);
        expect(cubit.state.showOfflineScreen, isFalse);
        expect(cubit.state.errorMessage, isNull);
      },
    );

    test('dismissOfflineScreen should hide offline screen', () async {
      createCubit();

      await Future<void>.delayed(Duration.zero);

      cubit.emit(
        const InternetState(isConnected: false, showOfflineScreen: true),
      );

      cubit.dismissOfflineScreen();

      expect(cubit.state.showOfflineScreen, isFalse);
    });

    test('checkConnection should show loading then success', () async {
      createCubit();

      await Future<void>.delayed(Duration.zero);

      final future = cubit.checkConnection();

      expect(cubit.state.isLoading, isTrue);

      await future;

      expect(cubit.state.isConnected, isTrue);
      expect(cubit.state.isLoading, isFalse);
      expect(cubit.state.showOfflineScreen, isFalse);
      expect(cubit.state.errorMessage, isNull);
    });

    test(
      'checkConnection should show offline state when disconnected',
      () async {
        createCubit(connectionResult: () async => false);

        await Future<void>.delayed(Duration.zero);

        await cubit.checkConnection();

        expect(cubit.state.isConnected, isFalse);
        expect(cubit.state.showOfflineScreen, isTrue);
        expect(
          cubit.state.errorMessage,
          'No internet connection. Please try again.',
        );
      },
    );

    test('should clear offline screen when app resumes', () async {
      createCubit();

      await Future<void>.delayed(Duration.zero);

      cubit.emit(
        const InternetState(
          isConnected: false,
          showOfflineScreen: true,
          isLoading: true,
        ),
      );

      cubit.didChangeAppLifecycleState(AppLifecycleState.resumed);

      expect(cubit.state.showOfflineScreen, isFalse);
      expect(cubit.state.isLoading, isFalse);
    });

    test('should ignore status changes while app is paused', () async {
      createCubit();

      await Future<void>.delayed(Duration.zero);

      cubit.emit(
        const InternetState(isConnected: false, showOfflineScreen: true),
      );

      cubit.didChangeAppLifecycleState(AppLifecycleState.paused);

      statusController.add(InternetStatus.connected);

      await Future<void>.delayed(Duration.zero);

      expect(cubit.state.isConnected, isFalse);
      expect(cubit.state.showOfflineScreen, isTrue);
    });

    test('should close without errors', () async {
      createCubit();

      await Future<void>.delayed(Duration.zero);

      await cubit.close();

      expect(cubit.isClosed, isTrue);
    });
  });
}
