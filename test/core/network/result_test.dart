import 'package:flutter_test/flutter_test.dart';
import 'package:movixapp/core/network/app_exceptions.dart';
import 'package:movixapp/core/network/result.dart';

void main() {
  group('Result', () {
    group('Success', () {
      test('Should pass the original data to success callback', () {
        final data = <String>['Movie 1', 'Movie 2'];
        final result = Success<List<String>>(data);

        final output = result.when(
          success: (value) => value,
          failure: (exception) => <String>[],
        );

        expect(output, same(data));
      });

      test('Should return success status and data', () {
        const result = Success<String>('Movie');

        expect(result.isSuccess, isTrue);
        expect(result.isFailure, isFalse);
        expect(result.dataOrNull, 'Movie');
        expect(result.exceptionOrNull, isNull);
      });

      test('Should handle nullable data types', () {
        const result = Success<int?>(null);

        expect(result.isSuccess, isTrue);
        expect(result.dataOrNull, isNull);
        expect(result.exceptionOrNull, isNull);
      });

      test('Should execute success callback in when()', () {
        const result = Success<int>(42);

        final output = result.when(
          success: (data) => 'Success: $data',
          failure: (exception) => 'Failure: ${exception.userMessage}',
        );

        expect(output, 'Success: 42');
      });
    });

    group('Failure', () {
      test('Should pass the original exception to failure callback', () {
        const exception = NetworkException(debugMessage: 'Connection failed');

        const result = Failure<String>(exception);

        final output = result.when(
          success: (_) => null,
          failure: (error) => error,
        );

        expect(output, same(exception));
      });

      test('Should return failure status and exception', () {
        const exception = NetworkException(debugMessage: 'Connection failed');

        const result = Failure<String>(exception);

        expect(result.isSuccess, isFalse);
        expect(result.isFailure, isTrue);
        expect(result.dataOrNull, isNull);
        expect(result.exceptionOrNull, same(exception));
      });

      test('Should execute failure callback in when()', () {
        const result = Failure<int>(
          NetworkException(debugMessage: 'No internet'),
        );

        final output = result.when(
          success: (data) => 'Success: $data',
          failure: (exception) => 'Failure: ${exception.debugMessage}',
        );

        expect(output, 'Failure: No internet');
      });

      test('Should preserve exception type and message', () {
        const exception = RequestTimeoutException(
          debugMessage: 'Request timed out',
        );

        const result = Failure<String>(exception);

        expect(result.exceptionOrNull, isA<RequestTimeoutException>());
        expect(result.exceptionOrNull?.debugMessage, 'Request timed out');
      });
    });
  });
}
