sealed class Result<T> {
  const Result();

  bool get isSuccess => this is Success<T>;
  bool get isFailure => this is FailureResult<T>;

  T? get valueOrNull => switch (this) {
        Success<T>(value: final value) => value,
        FailureResult<T>() => null,
      };

  Failure? get failureOrNull => switch (this) {
        Success<T>() => null,
        FailureResult<T>(failure: final failure) => failure,
      };
}

class Success<T> extends Result<T> {
  final T value;

  const Success(this.value);
}

class FailureResult<T> extends Result<T> {
  final Failure failure;

  const FailureResult(this.failure);
}

class Failure {
  final String code;
  final String message;
  final Object? cause;

  const Failure({
    required this.code,
    required this.message,
    this.cause,
  });
}
