import 'package:fair_share/src/core/errors/result.dart';

class ErrorMapper {
  const ErrorMapper();

  Failure map(Object error, [StackTrace? stackTrace]) {
    if (error is Failure) {
      return error;
    }

    return Failure(
      code: 'unknown',
      message: 'Unexpected error',
      cause: error,
    );
  }
}
