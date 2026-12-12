/// Deterministic one-shot failure controls for the mock API.
///
/// Flags are consumed exactly once and then reset, so failures are
/// reproducible and never random. Used for assessment verification of
/// the error state and optimistic rollback behaviour.
class DebugFailureController {
  DebugFailureController();

  bool _failNextLoad = false;
  bool _failNextSave = false;

  /// Whether the next load operation should fail once.
  bool get failNextLoad => _failNextLoad;

  /// Whether the next save operation should fail once.
  bool get failNextSave => _failNextSave;

  /// Enable a one-shot load failure. Consumed and reset after a single load.
  void enableFailNextLoad() {
    _failNextLoad = true;
  }

  /// Enable a one-shot save failure. Consumed and reset after a single save.
  void enableFailNextSave() {
    _failNextSave = true;
  }

  /// Consume and return whether the next load should fail, then reset.
  bool consumeFailNextLoad() {
    final shouldFail = _failNextLoad;
    _failNextLoad = false;
    return shouldFail;
  }

  /// Consume and return whether the next save should fail, then reset.
  bool consumeFailNextSave() {
    final shouldFail = _failNextSave;
    _failNextSave = false;
    return shouldFail;
  }
}
