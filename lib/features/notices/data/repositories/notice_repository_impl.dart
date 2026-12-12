import 'package:notice101/features/notices/data/datasources/mock_notice_api.dart';
import 'package:notice101/features/notices/domain/entities/notice.dart';
import 'package:notice101/features/notices/domain/entities/notice_failure.dart';
import 'package:notice101/features/notices/domain/entities/notice_filter.dart';
import 'package:notice101/features/notices/domain/repositories/notice_repository.dart';

/// Repository implementation backed by the mock API.
///
/// Local storage persistence is added in Phase 4. This phase delegates
/// directly to the mock API, wrapping results in [NoticeResult].
class NoticeRepositoryImpl implements NoticeRepository {
  NoticeRepositoryImpl(this.api);

  final MockNoticeApi api;
  NoticeFilter _selectedFilter = NoticeFilter.all;

  @override
  Future<NoticeResult<List<Notice>>> getNotices() async {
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
    try {
      await api.markRead(noticeId);
      return const NoticeSuccess(null);
    } on SaveApiException {
      return const NoticeError(SaveFailure());
    } catch (_) {
      return const NoticeError(SaveFailure());
    }
  }

  @override
  Future<NoticeResult<void>> markAllNoticesRead() async {
    try {
      await api.markAllRead();
      return const NoticeSuccess(null);
    } on SaveApiException {
      return const NoticeError(SaveFailure());
    } catch (_) {
      return const NoticeError(SaveFailure());
    }
  }

  @override
  NoticeFilter get selectedFilter => _selectedFilter;

  @override
  void setFilter(NoticeFilter filter) {
    _selectedFilter = filter;
  }
}
