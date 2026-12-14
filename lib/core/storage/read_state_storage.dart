/// Abstract storage for persisting notice read flags keyed by notice ID.
///
/// Implementations are kept out of the presentation layer. The repository
/// merges persisted flags onto the bundled mock data at startup.
abstract class ReadStateStorage {
  /// Returns stored read-state overrides keyed by notice ID.
  Future<Map<String, bool>> getReadFlags();

  /// Persists read-state overrides keyed by notice ID.
  Future<void> saveReadFlags(Map<String, bool> readFlags);

  /// Adds a single notice ID to the read set.
  Future<void> markRead(String noticeId);

  /// Removes a single notice ID from the read set (used for rollback).
  Future<void> markUnread(String noticeId);

  /// Clears all persisted read flags.
  Future<void> clear();
}
