/// Why an operation failed.
sealed class Failure {
  const new(this.message);

  /// Human-readable reason.
  final String message;
}

/// Input did not pass validation.
final class ValidationFailure extends Failure {
  /// Creates a failure with [message].
  const new(super.message);
}

/// The thing asked for does not exist, or is deleted.
final class NotFoundFailure extends Failure {
  /// Creates a failure with [message].
  const new(super.message);
}
