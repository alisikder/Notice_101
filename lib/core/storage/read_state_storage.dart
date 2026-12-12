/// Abstract storage for persisting notice read flags keyed by notice ID.
///
/// Implementations are kept out of the presentation layer. The repository
/// merges persisted flags onto the bundled mock data at startup.
abstract class ReadStateStorage {
  /// Returns the set of notice IDs that have been marked read.
  Future<Set<String>> getReadIds();

  /// Persists the given set of read notice IDs.
  Future<void> saveReadIds(Set<String> readIds);

  /// Adds a single notice ID to the read set.
  Future<void> markRead(String noticeId);

  /// Removes a single notice ID from the read set (used for rollback).
  Future<void> markUnread(String noticeId);

  /// Clears all persisted read flags.
  Future<void> clear();
}
