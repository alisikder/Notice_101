/// Typed failure hierarchy for domain operations.
///
/// Keeps Dio/raw exceptions out of domain and presentation layers.
/// Presentation maps these to user-friendly messages.
sealed class NoticeFailure {
  const NoticeFailure();

  /// User-safe message key for localization (without the `error_` prefix).
  String get messageKey;
}

/// Load operation failed (e.g., mock API load failure).
class LoadFailure extends NoticeFailure {
  const LoadFailure();

  @override
  String get messageKey => 'error_load_failed';
}

/// Save operation failed (e.g., mock API save failure).
class SaveFailure extends NoticeFailure {
  const SaveFailure();

  @override
  String get messageKey => 'error_save_failed';
}

/// No data available (empty result).
class EmptyFailure extends NoticeFailure {
  const EmptyFailure();

  @override
  String get messageKey => 'error_empty';
}

/// Result wrapper: either success data or a typed failure.
sealed class NoticeResult<T> {
  const NoticeResult();
}

/// Successful result carrying data.
final class NoticeSuccess<T> extends NoticeResult<T> {
  const NoticeSuccess(this.data);

  final T data;
}

/// Failed result carrying a typed [NoticeFailure].
final class NoticeError<T> extends NoticeResult<T> {
  const NoticeError(this.failure);

  final NoticeFailure failure;
}
