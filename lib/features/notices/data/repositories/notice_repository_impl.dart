import 'package:notice101/core/storage/read_state_storage.dart';
import 'package:notice101/features/notices/data/datasources/mock_notice_api.dart';
import 'package:notice101/features/notices/domain/entities/notice.dart';
import 'package:notice101/features/notices/domain/entities/notice_failure.dart';
import 'package:notice101/features/notices/domain/entities/notice_filter.dart';
import 'package:notice101/features/notices/domain/repositories/notice_repository.dart';

/// Repository implementation backed by the mock API and local storage.
///
/// On first load, merges persisted read flags from storage onto the mock
/// API's in-memory state. Persists only after successful saves.
class NoticeRepositoryImpl implements NoticeRepository {
  NoticeRepositoryImpl(this.api, this.storage);

  final MockNoticeApi api;
  final ReadStateStorage storage;
  NoticeFilter? _selectedFilter;
  bool _storageMerged = false;

  @override
  Future<NoticeResult<List<Notice>>> getNotices() async {
    await _mergeStorageOnce();
    try {
      final dtos = await api.fetchAll();
      return NoticeSuccess(dtos.map((dto) => dto.toDomain()).toList());
    } on LoadApiException {
      return const NoticeError(LoadFailure());
    } catch (_) {
      return const NoticeError(LoadFailure());
    }
  }

  @override
  Future<NoticeResult<List<Notice>>> getUnreadNotices() async {
    await _mergeStorageOnce();
    try {
      final dtos = await api.fetchUnread();
      return NoticeSuccess(dtos.map((dto) => dto.toDomain()).toList());
    } on LoadApiException {
      return const NoticeError(LoadFailure());
    } catch (_) {
      return const NoticeError(LoadFailure());
    }
  }

  @override
  Future<NoticeResult<void>> markNoticeRead(String noticeId) async {
    await _mergeStorageOnce();
    try {
      await api.markRead(noticeId);
      await storage.markRead(noticeId);
      return const NoticeSuccess(null);
    } on SaveApiException {
      return const NoticeError(SaveFailure());
    } catch (_) {
      return const NoticeError(SaveFailure());
    }
  }

  @override
  Future<NoticeResult<void>> markNoticeUnread(String noticeId) async {
    await _mergeStorageOnce();
    try {
      await api.markUnread(noticeId);
      await storage.markUnread(noticeId);
      return const NoticeSuccess(null);
    } on SaveApiException {
      return const NoticeError(SaveFailure());
    } catch (_) {
      return const NoticeError(SaveFailure());
    }
  }

  @override
  Future<NoticeResult<void>> markAllNoticesRead() async {
    await _mergeStorageOnce();
    try {
      await api.markAllRead();
      // Merge all notice IDs as read into existing persisted flags.
      final existing = await storage.getReadFlags();
      for (final id in api.noticeIds) {
        existing[id] = true;
      }
      await storage.saveReadFlags(existing);
      return const NoticeSuccess(null);
    } on SaveApiException {
      return const NoticeError(SaveFailure());
    } catch (_) {
      return const NoticeError(SaveFailure());
    }
  }

  @override
  NoticeFilter? get selectedFilter => _selectedFilter;

  @override
  void setFilter(NoticeFilter filter) {
    // Toggle: clicking the same filter deselects it (null = show all).
    if (_selectedFilter == filter) {
      _selectedFilter = null;
    } else {
      _selectedFilter = filter;
    }
  }

  /// Merges persisted read flags from storage onto the mock API exactly once.
  Future<void> _mergeStorageOnce() async {
    if (_storageMerged) return;
    final persistedFlags = await storage.getReadFlags();
    api.applyPersistedReadFlags(persistedFlags);
    _storageMerged = true;
  }
}
