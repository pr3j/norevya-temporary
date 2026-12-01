import 'package:norevya/core/errors/failure.dart';

sealed class Result<T> {
  const Result();

  bool get isSuccess => this is Success<T>;
  bool get isFailure => this is ResultError<T>;

  R when<R>({
    required R Function(T value) success,
    required R Function(Failure failure) failure,
  }) {
    final self = this;
    if (self is Success<T>) return success(self.value);
    if (self is ResultError<T>) return failure(self.failure);
    throw StateError('Unhandled Result subtype: $self');
  }
}

final class Success<T> extends Result<T> {
  const Success(this.value);
  final T value;
}

final class ResultError<T> extends Result<T> {
  const ResultError(this.failure);
  final Failure failure;
}
