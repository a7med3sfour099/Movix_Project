import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:movixapp/core/network/app_exceptions.dart';
import 'package:movixapp/core/network/result.dart';
import 'package:movixapp/features/home/cubit/section_cubit.dart';
import 'package:movixapp/features/home/cubit/section_state.dart';
import 'package:movixapp/features/home/data/media_item.dart';

void main() {
  group('SectionCubit', () {
    final testItems = [
      MediaItem(
        id: 1,
        title: 'Test Movie',
        year: '2026',
        date: '2026-01-01',
        type: 'movie',
        rating: '8.5',
      ),
    ];

    test('initial state should be SectionInitial', () async {
      final cubit = SectionCubit(() async => const Success([]));

      expect(cubit.state, isA<SectionInitial>());

      await cubit.close();
    });

    test('should emit Loading then Loaded on success', () async {
      final cubit = SectionCubit(() async => Success(testItems));

      final expectation = expectLater(
        cubit.stream,
        emitsInOrder([
          isA<SectionLoading>(),
          isA<SectionLoaded>().having(
            (state) => state.items,
            'items',
            testItems,
          ),
        ]),
      );

      await cubit.loadItems();
      await cubit.close();
      await expectation;
    });

    test('should emit Loading then Loaded with empty list', () async {
      final cubit = SectionCubit(() async => const Success([]));

      expectLater(
        cubit.stream,
        emitsInOrder([
          isA<SectionLoading>(),
          isA<SectionLoaded>().having((state) => state.items, 'items', isEmpty),
        ]),
      );

      await cubit.loadItems();
      await cubit.close();
    });

    test('should emit Loading then Failure on error', () async {
      final cubit = SectionCubit(
        () async =>
            const Failure(NetworkException()),
      );

      expectLater(
        cubit.stream,
        emitsInOrder([
          isA<SectionLoading>(),
          isA<SectionFailure>().having(
            (state) => state.message,
            'message',
            isA<NetworkException>(),
          ),
        ]),
      );

      await cubit.loadItems();
      await cubit.close();
    });

    test('should not emit a state after cubit is closed', () async {
      final completer = Completer<Result<List<MediaItem>>>();
      final cubit = SectionCubit(() => completer.future);

      final loadingFuture = cubit.loadItems();

      expect(cubit.state, isA<SectionLoading>());

      await cubit.close();

      completer.complete(Success(testItems));
      await loadingFuture;

      expect(cubit.state, isA<SectionLoading>());
    });
  });
}
