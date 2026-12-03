import 'package:kharcha/core/result/failure.dart';

/// Success value or [Failure].
sealed class Result<T> {
  const new();
}

/// Success.
final class Ok<T> extends Result<T> {
  /// Wraps [value].
  const new(this.value);

  /// The result.
  final T value;
}

/// Failure.
final class Err<T> extends Result<T> {
  /// Wraps [failure].
  const new(this.failure);

  /// What went wrong.
  final Failure failure;
}
